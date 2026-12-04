import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:printing/printing.dart';

import '../model/project.dart';
import '../render/compose.dart';
import '../render/pdf_export.dart';
import '../render/sheet.dart';
import '../storage/history.dart';
import '../storage/store.dart';
import '../theme/tokens.dart';
import '../widgets/sheet_preview.dart';
import '../widgets/template_view.dart';

class EditorScreen extends StatefulWidget {
  final Project project;
  const EditorScreen({super.key, required this.project});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> with WidgetsBindingObserver {
  late Project project;
  final history = EditHistory();
  Timer? timer;
  int step = 0;
  int page = 0;
  bool busy = false;
  String? saveError;

  @override
  void initState() {
    super.initState();
    project = widget.project.clone();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    timer?.cancel();
    store.save(project).catchError((_) {});
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      unawaited(save());
    }
  }

  void discrete(VoidCallback action) {
    final before = project.clone();
    setState(() {
      action();
      history.discrete(before);
    });
    unawaited(save());
  }

  void editText(VoidCallback action) {
    history.textEdit(project);
    setState(action);
    timer?.cancel();
    timer = Timer(const Duration(milliseconds: 500), save);
  }

  Future<void> save() async {
    try {
      await store.save(project);
      if (mounted) setState(() => saveError = null);
    } catch (_) {
      if (mounted) {
        setState(() => saveError = 'تعذّر الحفظ. تأكد من مساحة الجهاز ثم أعد المحاولة.');
      }
    }
  }

  void undo() {
    final restored = history.undo(project);
    if (restored == null) return;
    HapticFeedback.selectionClick();
    setState(() => project = restored);
    unawaited(save());
  }

  void redo() {
    final restored = history.redo(project);
    if (restored == null) return;
    HapticFeedback.selectionClick();
    setState(() => project = restored);
    unawaited(save());
  }

  void message(String value) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(value)));
  }

  Future<void> pickImages() async {
    try {
      final files = await ImagePicker().pickMultiImage(maxWidth: 2400, imageQuality: 90);
      if (!mounted || files.isEmpty) return;
      final bytes = await Future.wait(files.map((file) => file.readAsBytes()));
      discrete(() {
        final empty = project.entries.where((entry) => entry.photoBytes == null).toList();
        for (var i = 0; i < bytes.length; i++) {
          if (i < empty.length) {
            empty[i].photoBytes = bytes[i];
            empty[i].photoDirty = true;
          } else {
            project.entries.add(
              Entry(photoBytes: bytes[i], photoDirty: true),
            );
          }
        }
      });
    } catch (_) {
      message('تعذّر فتح الصور. تقدر تحاول مرة ثانية.');
    }
  }

  Future<void> pickBackground() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['png', 'jpg', 'jpeg', 'pdf'],
        withData: true,
      );
      if (result == null) return;
      final file = result.files.single;
      final bytes = file.bytes ?? await File(file.path!).readAsBytes();
      var selected = bytes;
      if (file.extension?.toLowerCase() == 'pdf') {
        if (!mounted) return;
        final controller = TextEditingController(text: '1');
        final pageNumber = await showDialog<int>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: const Text('أي صفحة تستخدم كخلفية؟'),
            content: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'رقم الصفحة'),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, int.tryParse(controller.text)),
                child: const Text('اختيار'),
              ),
            ],
          ),
        );
        if (pageNumber == null || pageNumber < 1) return;
        selected = await (await Printing.raster(bytes, pages: [pageNumber - 1], dpi: 120).first).toPng();
      }
      if (!mounted) return;
      discrete(() {
        project.backgroundBytes = selected;
        project.backgroundDirty = true;
      });
    } catch (_) {
      message('تعذّر فتح الملف. اختر صورة أو PDF غير محمي.');
    }
  }

  Future<void> pasteNames() async {
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('كل اسم في سطر'),
        content: TextField(
          controller: controller,
          minLines: 5,
          maxLines: 10,
          decoration: const InputDecoration(hintText: 'نورة محمد\nمريم جابر'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('إلغاء')),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('تطبيق'),
          ),
        ],
      ),
    );
    if (text == null || text.trim().isEmpty) return;
    final names = text.split('\n').map((line) => line.trim()).where((line) => line.isNotEmpty).toList();
    discrete(() {
      for (var i = 0; i < names.length; i++) {
        if (i >= project.entries.length) project.entries.add(Entry());
        project.entries[i].name = names[i];
      }
    });
  }

  Future<void> exportPdf() async {
    if (project.entries.isEmpty) {
      message('أضف نسخة واحدة على الأقل.');
      return;
    }
    final missing = project.entries.where((entry) => entry.name.trim().isEmpty).length;
    if (missing > 0 && !project.blankNames) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('راجع الأسماء'),
          content: Text('عندك $missing نسخة بدون اسم. تبي تكمل بخانات فارغة؟'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('أراجعها')),
            TextButton(onPressed: () => Navigator.pop(dialogContext, true), child: const Text('أكمل')),
          ],
        ),
      );
      if (proceed != true || !mounted) return;
    }
    setState(() => busy = true);
    try {
      await save();
      final bytes = await Documents.build(project);
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('معاينة الطباعة')),
            body: PdfPreview(
              build: (_) async => bytes,
              canChangePageFormat: false,
              canChangeOrientation: false,
              pdfFileName: 'qawalib-${project.id}.pdf',
              actions: [
                PdfPreviewAction(
                  icon: const Icon(Icons.save_alt),
                  onPressed: (context, build, format) async {
                    await FilePicker.platform.saveFile(
                      fileName: 'qawalib-${project.id}.pdf',
                      bytes: bytes,
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      );
    } catch (_) {
      message('تعذّر تصدير الملف. جرّب تقليل حجم الصور أو عدد النسخ.');
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final template = project.template;
    final plan = planSheet(template.width, template.height);
    return PopScope(
      canPop: !busy,
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        appBar: AppBar(
          title: const Text('تعديل القالب'),
          actions: [
            IconButton(
              tooltip: 'تراجع',
              onPressed: history.canUndo ? undo : null,
              icon: const Icon(Icons.undo),
            ),
            IconButton(
              tooltip: 'إعادة',
              onPressed: history.canRedo ? redo : null,
              icon: const Icon(Icons.redo),
            ),
          ],
        ),
        body: Column(
          children: [
            if (saveError != null)
              MaterialBanner(
                content: Text(saveError!),
                backgroundColor: QawalibColors.lilac,
                actions: [
                  TextButton(onPressed: save, child: const Text('إعادة الحفظ')),
                ],
              ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: QawalibColors.lilac,
                  borderRadius: BorderRadius.circular(QawalibRadius.lg),
                ),
                child: SizedBox(
                  height: 210,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: TemplateImageLayer(
                      template: template,
                      project: project,
                      entry: project.entries.isEmpty ? null : project.entries.first,
                      pageIndex: page,
                      placeholders: true,
                    ),
                  ),
                ),
              ),
            ),
            if (template.pages.length > 1)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: SegmentedButton<int>(
                  segments: [
                    for (var i = 0; i < template.pages.length; i++)
                      ButtonSegment(value: i, label: Text(template.pages[i].name)),
                  ],
                  selected: {page},
                  onSelectionChanged: (value) => setState(() => page = value.first),
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('التصميم')),
                  ButtonSegment(value: 1, label: Text('الأسماء')),
                  ButtonSegment(value: 2, label: Text('المراجعة')),
                ],
                selected: {step},
                onSelectionChanged: (value) {
                  HapticFeedback.selectionClick();
                  setState(() => step = value.first);
                },
              ),
            ),
            Expanded(
              child: ListView(
                keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
                children: [
                  if (step == 0) ...designFields(),
                  if (step == 1) ...entryFields(),
                  if (step == 2) ...reviewFields(plan),
                ],
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: busy
                        ? null
                        : () {
                            HapticFeedback.lightImpact();
                            if (step < 2) {
                              setState(() => step++);
                            } else {
                              exportPdf();
                            }
                          },
                    icon: busy
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Icon(step < 2 ? Icons.arrow_forward : Icons.picture_as_pdf_outlined),
                    label: Text(
                      busy ? 'نجهّز ملف الطباعة…' : step < 2 ? 'متابعة' : 'معاينة وحفظ PDF',
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> designFields() {
    return [
      field('عنوان القالب', project.heading, (value) => editText(() => project.heading = value)),
      field('اسم الجهة', project.fixedText, (value) => editText(() => project.fixedText = value)),
      field(
        'النص الثابت',
        project.message,
        (value) => editText(() => project.message = value),
        lines: 3,
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('خطوط فقط للتلوين باليد'),
        subtitle: const Text('نطبع الحدود بدون تعبئة. التلوين يكون بالقلم على الورق، مو داخل التطبيق.'),
        value: project.outline,
        onChanged: (value) => discrete(() => project.outline = value),
      ),
      if (project.backgroundBytes != null && project.outline)
        const Text('الخلفية المستوردة تبقى بألوانها. الرسم الخطي هو زخارف القالب.'),
      slider(
        'حجم الاسم',
        project.nameScale,
        0.7,
        1.6,
        (value) => discrete(() => project.nameScale = value),
      ),
      OutlinedButton.icon(
        onPressed: pickBackground,
        icon: const Icon(Icons.image_outlined),
        label: const Text('استورد صورة أو صفحة PDF'),
      ),
      if (project.backgroundBytes != null)
        TextButton(
          onPressed: () => discrete(() {
            project.backgroundBytes = null;
            project.backgroundPath = null;
            project.backgroundDirty = false;
          }),
          child: const Text('استرجاع خلفية القالب'),
        ),
    ];
  }

  List<Widget> entryFields() {
    return [
      Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          OutlinedButton.icon(
            onPressed: pasteNames,
            icon: const Icon(Icons.paste),
            label: const Text('لصق الأسماء'),
          ),
          if (project.template.photo)
            OutlinedButton.icon(
              onPressed: pickImages,
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('اختيار الصور'),
            ),
          TextButton.icon(
            onPressed: () => discrete(() => project.entries.add(Entry())),
            icon: const Icon(Icons.add),
            label: const Text('أضف نسخة'),
          ),
        ],
      ),
      const SizedBox(height: 8),
      const Text('راجع كل اسم بجانب صورته قبل الطباعة.'),
      const SizedBox(height: 12),
      for (var i = 0; i < project.entries.length; i++) entryCard(i),
    ];
  }

  Widget entryCard(int index) {
    final entry = project.entries[index];
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: QawalibColors.white,
        borderRadius: BorderRadius.circular(QawalibRadius.md),
        border: Border.all(color: QawalibColors.line),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (entry.photoBytes != null)
                Padding(
                  padding: const EdgeInsets.only(left: 10),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.memory(entry.photoBytes!, width: 52, height: 64, fit: BoxFit.cover),
                  ),
                ),
              Expanded(
                child: Column(
                  children: [
                    field(
                      'الاسم ${index + 1}',
                      entry.name,
                      (value) => editText(() => entry.name = value),
                    ),
                    field(
                      'التفاصيل ${index + 1}',
                      entry.detail,
                      (value) => editText(() => entry.detail = value),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'حذف النسخة',
                onPressed: project.entries.length < 2
                    ? null
                    : () => discrete(() => project.entries.removeAt(index)),
                icon: const Icon(Icons.remove_circle_outline),
              ),
            ],
          ),
          if (entry.photoBytes != null) ...[
            slider('تكبير الصورة', entry.zoom, 1, 3, (value) => discrete(() => entry.zoom = value)),
            slider('إزاحة أفقية', entry.dx, -1, 1, (value) => discrete(() => entry.dx = value)),
            slider('إزاحة رأسية', entry.dy, -1, 1, (value) => discrete(() => entry.dy = value)),
          ],
        ],
      ),
    );
  }

  List<Widget> reviewFields(Imposition plan) {
    final warnings = <String>[];
    for (var i = 0; i < project.entries.length; i++) {
      for (var side = 0; side < project.template.pages.length; side++) {
        final result = compose(
          template: project.template,
          project: project,
          pageIndex: side,
          entry: project.entries[i],
        );
        for (final op in result.overflows) {
          warnings.add('النسخة ${i + 1}: ${_roleLabel(op.role)} يتجاوز الإطار');
        }
      }
      if (project.entries[i].name.trim().isEmpty && !project.blankNames) {
        warnings.add('النسخة ${i + 1}: الاسم فاضي');
      }
    }
    return [
      Text(
        '${project.entries.length} نسخة · ${project.template.sizeLabel}',
        style: const TextStyle(
          fontFamily: QawalibType.display,
          fontWeight: FontWeight.w700,
          fontSize: 20,
        ),
      ),
      const SizedBox(height: 6),
      Text('في الورقة ${plan.cols} × ${plan.rows}. اختر «الحجم الفعلي ١٠٠٪» عند الطباعة.'),
      const SizedBox(height: 12),
      if (warnings.isEmpty)
        const ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.check_circle, color: QawalibColors.success),
          title: Text('النصوص داخل الإطارات'),
        )
      else
        for (final warning in warnings)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.warning_amber_rounded, color: QawalibColors.clay),
            title: Text(warning),
          ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('اترك الأسماء للكتابة بالقلم'),
        value: project.blankNames,
        onChanged: (value) => discrete(() => project.blankNames = value),
      ),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('علامات القص'),
        subtitle: const Text('خطوط خارج القص للبطاقات، وداخل الزوايا إذا الصفحة ممتلئة.'),
        value: project.cropMarks,
        onChanged: (value) => discrete(() => project.cropMarks = value),
      ),
      Row(
        children: [
          const Text('تكرار كل نسخة'),
          const Spacer(),
          IconButton(
            tooltip: 'تقليل النسخ',
            onPressed: project.copies > 1 ? () => discrete(() => project.copies--) : null,
            icon: const Icon(Icons.remove),
          ),
          Text('${project.copies}'),
          IconButton(
            tooltip: 'زيادة النسخ',
            onPressed: project.copies < 20 ? () => discrete(() => project.copies++) : null,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      if (project.template.duplex)
        const Padding(
          padding: EdgeInsets.only(bottom: 8),
          child: Text('للوجهين: جرّب قلب الورقة على الحافة القصيرة قبل طباعة الدفعة.'),
        ),
      const SizedBox(height: 8),
      const Text('معاينة الورقة'),
      const SizedBox(height: 8),
      SheetPreview(project: project),
      if (project.template.duplex) ...[
        const SizedBox(height: 12),
        const Text('الوجه الخلفي'),
        const SizedBox(height: 8),
        SheetPreview(project: project, back: true),
      ],
    ];
  }

  Widget field(String label, String value, ValueChanged<String> onChanged, {int lines = 1}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        key: ValueKey('$label-${history.generation}'),
        initialValue: value,
        maxLines: lines,
        textInputAction: lines == 1 ? TextInputAction.next : TextInputAction.newline,
        decoration: InputDecoration(labelText: label),
        onChanged: onChanged,
      ),
    );
  }

  Widget slider(String label, double value, double min, double max, ValueChanged<double> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label  ${value.toStringAsFixed(1)}'),
        Slider(
          value: value.clamp(min, max),
          min: min,
          max: max,
          onChanged: onChanged,
        ),
      ],
    );
  }
}

String _roleLabel(String role) {
  switch (role) {
    case 'heading':
      return 'العنوان';
    case 'name':
      return 'الاسم';
    case 'message':
      return 'النص';
    case 'detail':
      return 'التفاصيل';
    case 'fixed':
      return 'اسم الجهة';
    default:
      return 'النص';
  }
}
