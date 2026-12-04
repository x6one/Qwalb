import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../services/face_photo.dart';

import 'package:printing/printing.dart';

import '../model/project.dart';
import '../render/compose.dart';
import '../render/sheet.dart';
import '../storage/history.dart';
import '../storage/store.dart';
import '../theme/tokens.dart';
import '../widgets/sheet_preview.dart';
import '../widgets/template_view.dart';
import 'export_screen.dart';

class EditorScreen extends StatefulWidget {
  final Project project;
  final String heroTag;
  const EditorScreen({super.key, required this.project, required this.heroTag});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen>
    with WidgetsBindingObserver {
  late Project project;
  final history = EditHistory();
  final scroll = ScrollController();
  final fieldKeys = <String, GlobalKey>{};
  String? activeLabel;
  Timer? timer;
  int step = 0;
  int page = 0;
  String? saveError;
  bool importingPhotos = false;

  @override
  void initState() {
    super.initState();
    project = widget.project.clone();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    timer?.cancel();
    scroll.dispose();
    store.save(project).catchError((_) {});
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) unawaited(save());
  }

  int _revealTicket = 0;

  void _scheduleReveal(double keyboard) {
    final label = activeLabel;
    if (keyboard <= 0 || label == null) return;
    final ticket = ++_revealTicket;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (ticket != _revealTicket || !mounted || !scroll.hasClients) return;
      final current = fieldKeys[label]?.currentContext;
      if (current == null || !current.mounted) return;
      final box = current.findRenderObject();
      if (box is! RenderBox || !box.hasSize) return;
      final top = box.localToGlobal(Offset.zero).dy;
      final bottom = top + box.size.height;
      final limit = MediaQuery.sizeOf(context).height - keyboard - 12;
      var delta = 0.0;
      if (bottom > limit) delta = bottom - limit;
      if (top - delta < 64) delta = top - 64;
      if (delta <= 0.5) return;
      final target = (scroll.offset + delta).clamp(
        0.0,
        scroll.position.maxScrollExtent,
      );
      scroll.jumpTo(target);
    });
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
        setState(
          () =>
              saveError = 'تعذّر الحفظ. تأكد من مساحة الجهاز ثم أعد المحاولة.',
        );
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

  Future<void> pickImages({int? replaceAt}) async {
    if (importingPhotos) return;
    importingPhotos = true;
    DialogRoute<void>? progressRoute;
    final progress = ValueNotifier<String>('نجهّز الصور تلقائيًا…');
    try {
      final picker = ImagePicker();
      final List<XFile> files;
      if (replaceAt != null) {
        final file = await picker.pickImage(
          source: ImageSource.gallery,
          maxWidth: 2400,
          maxHeight: 2400,
          imageQuality: 95,
        );
        files = file == null ? [] : [file];
      } else {
        files = await picker.pickMultiImage(
          maxWidth: 2400,
          maxHeight: 2400,
          imageQuality: 95,
        );
      }
      if (!mounted || files.isEmpty) return;
      final navigator = Navigator.of(context);
      progressRoute = DialogRoute<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => PopScope(
          canPop: false,
          child: AlertDialog(
            content: ValueListenableBuilder<String>(
              valueListenable: progress,
              builder: (_, value, child) => Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 20),
                  Text(value),
                ],
              ),
            ),
          ),
        ),
      );
      unawaited(navigator.push(progressRoute));
      final target = photoTarget(project.template);
      final prepared =
          <({Uint8List bytes, Uint8List source, String? warning})?>[];
      for (var i = 0; i < files.length; i++) {
        progress.value = 'نضبط الصورة ${i + 1} من ${files.length}';
        try {
          final source = await files[i].readAsBytes();
          final fit = await prepareFace(
            source,
            aspect: target.aspect,
            character: target.character,
          );
          prepared.add((
            bytes: fit.bytes,
            source: source,
            warning: fit.warning,
          ));
        } catch (_) {
          prepared.add(null);
        }
        if (!mounted) return;
      }
      discrete(
        () => assignImportedPhotos(project, prepared, replaceAt: replaceAt),
      );
      final failed = prepared.where((e) => e == null).length;
      final warnings = prepared.where((e) => e?.warning != null).length;
      if (failed > 0) {
        message(
          'تعذّر قراءة $failed صورة. احتفظنا بترتيب الأسماء؛ أعد اختيار الصور الناقصة.',
        );
      } else if (warnings > 0) {
        message(
          'تم التركيب تلقائيًا، وتوجد $warnings صورة عليها ملاحظة في المعاينة.',
        );
      }
    } catch (_) {
      message('تعذّر فتح الصور. حاول مرة أخرى.');
    } finally {
      final route = progressRoute;
      if (route != null && route.isActive) {
        route.navigator?.removeRoute(route);
      }
      progress.dispose();
      importingPhotos = false;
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
            title: const Text('أي صفحة خلفية؟'),
            content: SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              child: TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                scrollPadding: const EdgeInsets.only(bottom: 96),
                onTapOutside: (_) =>
                    FocusManager.instance.primaryFocus?.unfocus(),
                decoration: const InputDecoration(labelText: 'رقم الصفحة'),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                onPressed: () =>
                    Navigator.pop(dialogContext, int.tryParse(controller.text)),
                child: const Text('اختيار'),
              ),
            ],
          ),
        );
        if (pageNumber == null || pageNumber < 1) return;
        selected = await (await Printing.raster(
          bytes,
          pages: [pageNumber - 1],
          dpi: 120,
        ).first).toPng();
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
    final text = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final view = View.of(sheetContext);
        final inset = view.viewInsets.bottom / view.devicePixelRatio;
        final available = (MediaQuery.sizeOf(sheetContext).height - inset - 8)
            .clamp(160.0, MediaQuery.sizeOf(sheetContext).height);
        final column = Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'كل اسم في سطر',
              style: Theme.of(sheetContext).textTheme.titleLarge?.copyWith(
                color: Theme.of(sheetContext).colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: controller,
              minLines: inset > 0 ? 3 : 5,
              maxLines: inset > 0 ? 5 : 8,
              scrollPadding: const EdgeInsets.only(bottom: 24),
              onTapOutside: (_) =>
                  FocusManager.instance.primaryFocus?.unfocus(),
              decoration: const InputDecoration(
                hintText: 'نورة محمد\nمريم جابر',
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: () => Navigator.pop(sheetContext, controller.text),
              child: const Text('تطبيق'),
            ),
          ],
        );
        return Padding(
          padding: EdgeInsets.only(bottom: inset),
          child: GestureDetector(
            onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
            behavior: HitTestBehavior.translucent,
            child: inset > 0
                ? SizedBox(
                    height: available,
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                      child: column,
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                    child: column,
                  ),
          ),
        );
      },
    );
    if (text == null || text.trim().isEmpty) return;
    final names = text
        .split('\n')
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toList();
    discrete(() {
      for (var i = 0; i < names.length; i++) {
        if (i >= project.entries.length) project.entries.add(Entry());
        project.entries[i].name = names[i];
      }
    });
  }

  Future<void> goExport() async {
    final missing = project.entries
        .where((entry) => entry.name.trim().isEmpty)
        .length;
    if (missing > 0 && !project.blankNames) {
      final proceed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('أسماء ناقصة'),
          content: Text('عندك $missing نسخة بدون اسم. تكمل بخانات فارغة؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('أراجع'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('أكمل'),
            ),
          ],
        ),
      );
      if (proceed != true || !mounted) return;
    }
    await save();
    if (!mounted) return;
    await Navigator.of(context).push(
      CupertinoPageRoute<void>(builder: (_) => ExportScreen(project: project)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final template = project.template;
    final plan = planSheet(template.width, template.height);
    final entry = project.entries.isEmpty ? null : project.entries.first;
    // This context is above the scaffold, so the inset is still the keyboard.
    // The scaffold then shortens the body by the same amount.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final typing = keyboard > 0;
    _scheduleReveal(keyboard);
    return Scaffold(
      resizeToAvoidBottomInset: false,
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
              backgroundColor: scheme.surfaceContainerHighest,
              actions: [
                TextButton(onPressed: save, child: const Text('إعادة الحفظ')),
              ],
            ),
          if (!typing)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(QawalibRadius.xl),
                ),
                child: SizedBox(
                  height: 210,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Hero(
                      tag: widget.heroTag,
                      child: AnimatedSwitcher(
                        duration: QawalibMotion.of(context, QawalibMotion.fast),
                        child: TemplateImageLayer(
                          key: ValueKey(project.outline),
                          template: template,
                          project: project,
                          entry: entry,
                          pageIndex: page,
                          placeholders: true,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (!typing && template.pages.length > 1)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: SegmentedButton<int>(
                segments: [
                  for (var i = 0; i < template.pages.length; i++)
                    ButtonSegment(
                      value: i,
                      label: Text(template.pages[i].name),
                    ),
                ],
                selected: {page},
                onSelectionChanged: (value) =>
                    setState(() => page = value.first),
              ),
            ),
          if (!typing)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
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
              key: const ValueKey('editor-fields'),
              controller: scroll,
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              physics: const AlwaysScrollableScrollPhysics(
                parent: BouncingScrollPhysics(),
              ),
              padding: EdgeInsets.fromLTRB(20, 16, 20, 28 + keyboard),
              children: [
                if (step == 0) ...designFields(),
                if (step == 1) ...entryFields(),
                if (step == 2) ...reviewFields(plan),
              ],
            ),
          ),
          if (!typing)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      HapticFeedback.lightImpact();
                      if (step < 2) {
                        setState(() => step++);
                      } else {
                        goExport();
                      }
                    },
                    child: Text(step < 2 ? 'متابعة' : 'معاينة وحفظ PDF'),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> designFields() => [
    field(
      'عنوان القالب',
      project.heading,
      (value) => editText(() => project.heading = value),
    ),
    field(
      'اسم الجهة',
      project.fixedText,
      (value) => editText(() => project.fixedText = value),
    ),
    field(
      'النص الثابت',
      project.message,
      (value) => editText(() => project.message = value),
      lines: 3,
    ),
    SwitchListTile(
      contentPadding: EdgeInsets.zero,
      title: const Text('خطوط فقط للتلوين باليد'),
      subtitle: const Text(
        'نطبع الحدود بدون تعبئة. التلوين على الورق، لا داخل التطبيق.',
      ),
      value: project.outline,
      onChanged: (value) => discrete(() => project.outline = value),
    ),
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
      label: const Text('خلفية من صورة أو PDF'),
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

  List<Widget> entryFields() => [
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
            onPressed: () => pickImages(),
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('إضافة صور'),
          ),
        TextButton.icon(
          onPressed: () => discrete(() => project.entries.add(Entry())),
          icon: const Icon(Icons.add),
          label: const Text('نسخة'),
        ),
      ],
    ),
    const SizedBox(height: 12),
    for (var i = 0; i < project.entries.length; i++) entryCard(i),
  ];

  Future<void> adjustFace(Entry entry) async {
    var zoom = entry.zoom, dx = entry.dx, dy = entry.dy;
    await showDialog<void>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, refresh) => AlertDialog(
          title: const Text('كبّر بإصبعين واسحب لضبط الوجه'),
          content: SizedBox(
            width: 280,
            height: 380,
            child: GestureDetector(
              onScaleStart: (_) {
                discrete(() {});
                zoom = entry.zoom;
                dx = entry.dx;
                dy = entry.dy;
              },
              onScaleUpdate: (details) {
                refresh(() {
                  entry.zoom = (zoom * details.scale).clamp(1.0, 3.0);
                  entry.dx = (dx - details.focalPointDelta.dx / 70).clamp(
                    -1.0,
                    1.0,
                  );
                  entry.dy = (dy - details.focalPointDelta.dy / 70).clamp(
                    -1.0,
                    1.0,
                  );
                  dx = entry.dx;
                  dy = entry.dy;
                });
              },
              child: TemplateView(
                template: project.template,
                project: project,
                entry: entry,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('تم'),
            ),
          ],
        ),
      ),
    );
    if (mounted) setState(() {});
    await save();
  }

  Widget entryCard(int index) {
    final entry = project.entries[index];
    final scheme = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(QawalibRadius.lg),
        border: Border.all(color: scheme.outline),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (entry.photoBytes != null)
                Padding(
                  padding: const EdgeInsetsDirectional.only(end: 10),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.memory(
                      entry.photoBytes!,
                      width: 52,
                      height: 64,
                      fit: BoxFit.cover,
                    ),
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
          if (entry.fitWarning != null)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                entry.fitWarning!,
                style: TextStyle(color: scheme.onSurface),
              ),
            ),
          if (project.template.photo)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => pickImages(replaceAt: index),
                icon: const Icon(Icons.photo_camera_outlined),
                label: Text(
                  entry.photoBytes == null ? 'أضف صورة' : 'استبدل الصورة',
                ),
              ),
            ),
          if (entry.photoBytes != null) ...[
            SwitchListTile(
              title: const Text('الوجه خطوط للتلوين'),
              value: entry.faceOutline,
              onChanged: (value) => discrete(() => entry.faceOutline = value),
            ),
            ExpansionTile(
              title: const Text('تعديل اختياري'),
              initiallyExpanded: !entry.automaticFaceFit,
              children: [
                TextButton.icon(
                  onPressed: () => adjustFace(entry),
                  icon: const Icon(Icons.pinch),
                  label: const Text('ضبط الوجه بإصبعين'),
                ),

                slider(
                  'تكبير القص',
                  entry.zoom,
                  1,
                  3,
                  (value) => discrete(() => entry.zoom = value),
                ),
                slider(
                  'إزاحة أفقية',
                  entry.dx,
                  -1,
                  1,
                  (value) => discrete(() => entry.dx = value),
                ),
                slider(
                  'إزاحة رأسية',
                  entry.dy,
                  -1,
                  1,
                  (value) => discrete(() => entry.dy = value),
                ),
              ],
            ),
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
        warnings.add('النسخة ${i + 1}: الاسم فارغ');
      }
    }
    final scheme = Theme.of(context).colorScheme;
    return [
      Text(
        '${project.entries.length} نسخة · ${project.template.sizeLabel}',
        style: Theme.of(context).textTheme.titleMedium,
      ),
      const SizedBox(height: 6),
      Text(
        'في الورقة ${plan.cols} × ${plan.rows}.',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
      const SizedBox(height: 8),
      if (warnings.isEmpty)
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(Icons.check_circle, color: scheme.tertiary),
          title: const Text('النصوص داخل الإطارات'),
        )
      else
        for (final warning in warnings)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.warning_amber_rounded, color: scheme.error),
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
        value: project.cropMarks,
        onChanged: (value) => discrete(() => project.cropMarks = value),
      ),
      Row(
        children: [
          const Text('تكرار كل نسخة'),
          const Spacer(),
          IconButton(
            tooltip: 'تقليل',
            onPressed: project.copies > 1
                ? () => discrete(() => project.copies--)
                : null,
            icon: const Icon(Icons.remove),
          ),
          Text('${project.copies}'),
          IconButton(
            tooltip: 'زيادة',
            onPressed: project.copies < 20
                ? () => discrete(() => project.copies++)
                : null,
            icon: const Icon(Icons.add),
          ),
        ],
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

  Widget field(
    String label,
    String value,
    ValueChanged<String> onChanged, {
    int lines = 1,
  }) {
    final anchor = fieldKeys.putIfAbsent(label, GlobalKey.new);
    return KeyedSubtree(
      key: anchor,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Builder(
          builder: (fieldContext) => TextFormField(
            key: ValueKey('$label-${history.generation}'),
            initialValue: value,
            maxLines: lines,
            textInputAction: lines == 1
                ? TextInputAction.next
                : TextInputAction.newline,
            decoration: InputDecoration(labelText: label),
            scrollPadding: const EdgeInsets.fromLTRB(20, 20, 20, 96),
            onTap: () => activeLabel = label,
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            onChanged: onChanged,
          ),
        ),
      ),
    );
  }

  Widget slider(
    String label,
    double value,
    double min,
    double max,
    ValueChanged<double> onChanged,
  ) {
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
