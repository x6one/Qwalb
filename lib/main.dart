// ignore_for_file: deprecated_member_use
// Keep compatibility with Flutter releases before Material UI's package split.
import 'dart:convert';
import 'dart:io';
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';
import 'package:printing/printing.dart';

import 'model.dart';
import 'storage.dart';
import 'document.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const Qawalib());
}

final store = ProjectStore();

class Qawalib extends StatelessWidget {
  const Qawalib({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'قوالب',
    debugShowCheckedModeBanner: false,
    locale: const Locale('ar'),
    supportedLocales: const [Locale('ar'), Locale('en')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: ThemeData(
      useMaterial3: true,
      fontFamily: 'Arabic',
      scaffoldBackgroundColor: paper,
      colorScheme: ColorScheme.fromSeed(
        seedColor: ink,
        primary: ink,
        secondary: coral,
        surface: paper,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: paper,
        centerTitle: false,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    ),
    home: const Opening(),
  );
}

class Opening extends StatefulWidget {
  const Opening({super.key});
  @override
  State<Opening> createState() => _OpeningState();
}

class _OpeningState extends State<Opening> with SingleTickerProviderStateMixin {
  late final AnimationController animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 950),
  );
  @override
  void initState() {
    super.initState();
    animation.forward();
  }

  @override
  void dispose() {
    animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return const LibraryScreen();
    return AnimatedBuilder(
      animation: animation,
      builder: (_, child) => Stack(
        children: [
          const LibraryScreen(),
          if (animation.value < 1)
            IgnorePointer(
              child: Opacity(
                opacity: (1 - (animation.value - .65).clamp(0, .35) / .35),
                child: Scaffold(
                  backgroundColor: ink,
                  body: Center(
                    child: Transform.scale(
                      scale:
                          .85 + .15 * Curves.easeOut.transform(animation.value),
                      child: Text(
                        animation.value < .24 ? 'ق' : 'قوالب',
                        style: const TextStyle(
                          color: coral,
                          fontSize: 76,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});
  @override
  State<LibraryScreen> createState() => _LibraryState();
}

class _LibraryState extends State<LibraryScreen> {
  List<Design> catalog = [];
  List<Project> projects = [];
  Set<String> favorites = {};
  int tab = 0;
  String category = 'الكل', query = '';
  bool loading = true;
  String? error;
  bool onlyFavorites = false;
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final data =
          jsonDecode(
                await rootBundle.loadString('assets/templates/catalog.json'),
              )
              as List;
      final saved = await store.list();
      final dir = await store.directory;
      final file = File('${dir.path}/favorites');
      final ids = await file.exists()
          ? Set<String>.from(jsonDecode(await file.readAsString()))
          : <String>{};
      if (mounted) {
        setState(() {
          catalog = data.map((e) => Design.fromJson(e)).toList();
          projects = saved;
          favorites = ids;
          loading = false;
          error = null;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          loading = false;
          error = 'تعذّر فتح المكتبة. حاول مرة أخرى.';
        });
      }
    }
  }

  Future<void> favorite(Design d) async {
    setState(() {
      favorites.contains(d.id) ? favorites.remove(d.id) : favorites.add(d.id);
    });
    try {
      final dir = await store.directory;
      await File(
        '${dir.path}/favorites',
      ).writeAsString(jsonEncode(favorites.toList()), flush: true);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('تعذّر حفظ المفضلة')));
      }
    }
  }

  Future<void> edit(Project p) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => Editor(project: p)),
    );
    await load();
  }

  @override
  Widget build(BuildContext context) {
    final list = catalog
        .where(
          (d) =>
              (category == 'الكل' || d.category == category) &&
              (!onlyFavorites || favorites.contains(d.id)) &&
              searchable(
                '${d.title} ${d.occasion} ${d.category}',
              ).contains(searchable(query)),
        )
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'قوالب',
          style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: () => showAboutDialog(
              context: context,
              applicationName: 'قوالب',
              applicationVersion: '0.1.0',
              children: [
                const Text(
                  'التصميم والطباعة على جهازك. الصور والمشاريع تُحفظ محليًا. احفظ نسخة من المشروع قبل حذف التطبيق.',
                ),
              ],
            ),
            icon: const Icon(Icons.info_outline),
            tooltip: 'عن التطبيق',
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : error != null
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(error!),
                  TextButton(onPressed: load, child: const Text('حاول مجددًا')),
                ],
              ),
            )
          : tab == 1
          ? projectsView()
          : CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(24, 8, 24, 16),
                    child: Text(
                      'وش ودّك تطبع اليوم؟',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: TextField(
                      onChanged: (v) => setState(() => query = v),
                      decoration: const InputDecoration(
                        hintText: 'ابحث عن شهادة، بطاقة، توزيعة…',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 76,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 16,
                      ),
                      children: [
                        for (final c in categories)
                          Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: ChoiceChip(
                              label: Text(c),
                              selected: c == category,
                              onSelected: (_) => setState(() => category = c),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      children: [
                        Text(
                          '${list.length} تصميم',
                          style: const TextStyle(color: Colors.black54),
                        ),
                        const Spacer(),
                        FilterChip(
                          label: const Text('المفضلة'),
                          selected: onlyFavorites,
                          onSelected: (v) => setState(() => onlyFavorites = v),
                        ),
                      ],
                    ),
                  ),
                ),
                if (list.isEmpty)
                  const SliverFillRemaining(
                    child: Center(
                      child: Text(
                        'ما لقينا قالبًا. جرّب كلمة ثانية أو غيّر القسم.',
                      ),
                    ),
                  ),
                SliverPadding(
                  padding: const EdgeInsets.all(20),
                  sliver: SliverLayoutBuilder(
                    builder: (context, constraints) {
                      final columns = (constraints.crossAxisExtent / 220)
                          .floor()
                          .clamp(2, 5);
                      return SliverGrid(
                        delegate: SliverChildBuilderDelegate((context, i) {
                          final d = list[i];
                          return InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () => edit(Project.create(d)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Stack(
                                    children: [
                                      Positioned.fill(
                                        child: Hero(
                                          tag: d.id,
                                          child: DesignCard(design: d),
                                        ),
                                      ),
                                      Positioned(
                                        left: 0,
                                        top: 0,
                                        child: IconButton(
                                          onPressed: () => favorite(d),
                                          icon: Icon(
                                            favorites.contains(d.id)
                                                ? Icons.favorite
                                                : Icons.favorite_border,
                                          ),
                                          tooltip: 'المفضلة',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(top: 10),
                                  child: Text(
                                    d.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                Text(
                                  '${d.width.toInt()} × ${d.height.toInt()} مم',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                          );
                        }, childCount: list.length),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: columns,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 24,
                          childAspectRatio: .76,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => edit(
          Project.create(
            const Design(
              id: 'custom',
              title: 'تصميمي',
              category: 'خاص',
              occasion: 'عام',
              width: 105,
              height: 148,
              style: 0,
              color: 0xff29263f,
              photo: true,
            ),
          ),
        ),
        icon: const Icon(Icons.add),
        label: const Text('تصميم جديد'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.grid_view_rounded),
            label: 'المكتبة',
          ),
          NavigationDestination(
            icon: Icon(Icons.folder_outlined),
            label: 'مشاريعي',
          ),
        ],
      ),
    );
  }

  Widget projectsView() => projects.isEmpty
      ? const Center(child: Text('ابدأ بقالب، وتلقى مشروعك محفوظًا هنا.'))
      : ListView.builder(
          padding: const EdgeInsets.only(bottom: 100),
          itemCount: projects.length,
          itemBuilder: (_, i) {
            final p = projects[i];
            return ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 10,
              ),
              leading: SizedBox(width: 54, child: DesignCard(design: p.design)),
              title: Text(p.heading),
              subtitle: Text('${p.entries.length} نسخة • ${p.design.category}'),
              trailing: PopupMenuButton<String>(
                onSelected: (v) async {
                  if (v == 'backup') {
                    await FilePicker.platform.saveFile(
                      dialogTitle: 'حفظ نسخة المشروع',
                      fileName: 'qawalib-${p.id}.json',
                      bytes: Uint8List.fromList(
                        utf8.encode(jsonEncode(p.toJson())),
                      ),
                    );
                  } else {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (c) => AlertDialog(
                        title: const Text('حذف المشروع؟'),
                        content: const Text(
                          'احفظ نسخة منه قبل الحذف إذا تحتاج ترجع له.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(c, false),
                            child: const Text('إلغاء'),
                          ),
                          TextButton(
                            onPressed: () => Navigator.pop(c, true),
                            child: const Text('حذف'),
                          ),
                        ],
                      ),
                    );
                    if (confirmed == true) {
                      await store.remove(p.id);
                      await load();
                    }
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'backup', child: Text('نسخة احتياطية')),
                  PopupMenuItem(value: 'delete', child: Text('حذف')),
                ],
              ),
              onTap: () => edit(p),
            );
          },
        );
}

class DesignCard extends StatelessWidget {
  final Design design;
  const DesignCard({super.key, required this.design});
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: Color(design.color).withValues(alpha: .10),
      borderRadius: BorderRadius.circular(18),
    ),
    padding: const EdgeInsets.all(18),
    child: Center(
      child: AspectRatio(
        aspectRatio: design.width / design.height,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(
              color: Color(design.color),
              width: design.style == 3 ? 4 : 1,
            ),
            borderRadius: BorderRadius.circular(design.style == 3 ? 12 : 0),
          ),
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (design.photo)
                Icon(
                  Icons.person_outline,
                  size: 24,
                  color: Color(design.color),
                ),
              Flexible(
                child: Text(
                  design.title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(design.color),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Container(width: 45, height: 1, color: Color(design.color)),
              const SizedBox(height: 6),
              const Text(
                'الاسم هنا',
                style: TextStyle(fontSize: 9, color: Colors.black54),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class Editor extends StatefulWidget {
  final Project project;
  const Editor({super.key, required this.project});
  @override
  State<Editor> createState() => _EditorState();
}

class _EditorState extends State<Editor> with WidgetsBindingObserver {
  late Project p;
  final history = <Project>[], redo = <Project>[];
  Timer? timer;
  int step = 0;
  bool busy = false;
  String? saveError;
  @override
  void initState() {
    super.initState();
    p = widget.project.clone();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    timer?.cancel();
    store.save(p).catchError((_) {});
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) save();
  }

  void change(VoidCallback action) {
    history.add(p.clone());
    if (history.length > 30) history.removeAt(0);
    redo.clear();
    setState(action);
    timer?.cancel();
    timer = Timer(const Duration(milliseconds: 600), save);
  }

  Future<void> save() async {
    try {
      await store.save(p);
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

  Future<void> images() async {
    try {
      final files = await ImagePicker().pickMultiImage(
        maxWidth: 2400,
        imageQuality: 90,
      );
      final data = await Future.wait(files.map((f) => f.readAsBytes()));
      if (!mounted || data.isEmpty) return;
      change(() {
        final slots = p.entries.where((e) => e.photo == null).toList();
        for (var i = 0; i < data.length; i++) {
          if (i < slots.length) {
            slots[i].photo = data[i];
          } else {
            p.entries.add(Entry(photo: data[i]));
          }
        }
      });
    } catch (_) {
      message('تعذّر فتح الصور. تقدر تحاول مرة ثانية.');
    }
  }

  void message(String value) {
    if (mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(value)));
    }
  }

  Future<void> background() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['png', 'jpg', 'jpeg', 'pdf'],
        withData: true,
      );
      if (result == null) return;
      final file = result.files.single;
      final bytes = file.bytes ?? await File(file.path!).readAsBytes();
      Uint8List selected = bytes;
      if (file.extension?.toLowerCase() == 'pdf') {
        if (!mounted) return;
        final controller = TextEditingController(text: '1');
        final page = await showDialog<int>(
          context: context,
          builder: (c) => AlertDialog(
            title: const Text('أي صفحة تستخدم كخلفية؟'),
            content: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'رقم الصفحة'),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c),
                child: const Text('إلغاء'),
              ),
              FilledButton(
                onPressed: () =>
                    Navigator.pop(c, int.tryParse(controller.text)),
                child: const Text('اختيار'),
              ),
            ],
          ),
        );
        if (page == null) return;
        if (page < 1) throw const FormatException('invalid page');
        selected = await (await Printing.raster(
          bytes,
          pages: [page - 1],
          dpi: 150,
        ).first).toPng();
      }
      if (mounted) change(() => p.background = selected);
    } catch (_) {
      message(
        'تعذّر فتح الصورة. اختر صورة أو ملف PDF مفتوحًا ورقم صفحة صحيحًا.',
      );
    }
  }

  Future<void> pasteNames() async {
    final controller = TextEditingController();
    final text = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('كل اسم في سطر'),
        content: TextField(
          controller: controller,
          minLines: 5,
          maxLines: 10,
          decoration: const InputDecoration(hintText: 'نورة محمد\nمريم جابر'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, controller.text),
            child: const Text('تطبيق'),
          ),
        ],
      ),
    );
    if (text == null || text.trim().isEmpty) return;
    final names = text
        .split('\n')
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    change(() {
      for (var i = 0; i < names.length; i++) {
        if (i >= p.entries.length) p.entries.add(Entry());
        p.entries[i].name = names[i];
      }
    });
  }

  Future<void> export() async {
    if (p.entries.isEmpty) {
      message('أضف نسخة واحدة على الأقل.');
      return;
    }
    final missing = p.entries.where((e) => e.name.trim().isEmpty).length;
    if (missing > 0 && !p.blankNames) {
      final ok = await showDialog<bool>(
        context: context,
        builder: (c) => AlertDialog(
          title: const Text('راجع الأسماء'),
          content: Text('عندك $missing نسخة بدون اسم. تبي تكمل بخانات فارغة؟'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('أراجعها'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('أكمل'),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }
    setState(() => busy = true);
    try {
      await save();
      final bytes = await Documents.build(p);
      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => Scaffold(
            appBar: AppBar(title: const Text('معاينة الطباعة')),
            body: PdfPreview(
              build: (_) => bytes,
              canChangePageFormat: false,
              canChangeOrientation: false,
              pdfFileName: 'qawalib-${p.id}.pdf',
              actions: [
                PdfPreviewAction(
                  icon: const Icon(Icons.save_alt),
                  onPressed: (context, build, format) async {
                    await FilePicker.platform.saveFile(
                      fileName: 'qawalib-${p.id}.pdf',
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

  Widget field(
    String label,
    String value,
    ValueChanged<String> onChanged, {
    int lines = 1,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: TextFormField(
      key: ValueKey('$label-${history.length}-${redo.length}'),
      initialValue: value,
      maxLines: lines,
      decoration: InputDecoration(labelText: label),
      onFieldSubmitted: (_) => save(),
      onChanged: onChanged,
    ),
  );
  Widget slider(
    String label,
    double value,
    double min,
    double max,
    ValueChanged<double> callback,
  ) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('$label  ${value.toStringAsFixed(1)}'),
      Slider(
        value: value.clamp(min, max),
        min: min,
        max: max,
        onChanged: callback,
      ),
    ],
  );
  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !busy,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('استوديو القالب'),
        actions: [
          IconButton(
            tooltip: 'تراجع',
            onPressed: history.isEmpty
                ? null
                : () {
                    setState(() {
                      redo.add(p.clone());
                      p = history.removeLast();
                    });
                    save();
                  },
            icon: const Icon(Icons.undo),
          ),
          IconButton(
            tooltip: 'إعادة',
            onPressed: redo.isEmpty
                ? null
                : () {
                    setState(() {
                      history.add(p.clone());
                      p = redo.removeLast();
                    });
                    save();
                  },
            icon: const Icon(Icons.redo),
          ),
        ],
      ),
      body: Column(
        children: [
          if (saveError != null)
            MaterialBanner(
              content: Text(saveError!),
              actions: [
                TextButton(onPressed: save, child: const Text('إعادة الحفظ')),
              ],
            ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: 0, label: Text('التصميم')),
                ButtonSegment(value: 1, label: Text('الأسماء والصور')),
                ButtonSegment(value: 2, label: Text('المراجعة')),
              ],
              selected: {step},
              onSelectionChanged: (s) => setState(() => step = s.first),
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) {
                final form = SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: step == 0
                      ? designForm()
                      : step == 1
                      ? entriesForm()
                      : review(),
                );
                if (box.maxWidth > 800) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: form),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: preview(),
                        ),
                      ),
                    ],
                  );
                }
                return form;
              },
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
              child: SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton.icon(
                  onPressed: busy
                      ? null
                      : step < 2
                      ? () => setState(() => step++)
                      : export,
                  icon: busy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Icon(
                          step < 2 ? Icons.arrow_forward : Icons.print_outlined,
                        ),
                  label: Text(
                    busy
                        ? 'نجهّز ملف الطباعة…'
                        : step < 2
                        ? 'متابعة'
                        : 'معاينة وحفظ PDF',
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
  Widget preview() => PdfPreview(
    key: ValueKey(jsonEncode(p.toJson()).hashCode),
    build: (_) => Documents.build(p),
    allowPrinting: false,
    allowSharing: false,
    canChangeOrientation: false,
    canChangePageFormat: false,
    canDebug: false,
    actions: const [],
  );
  Widget designForm() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        height: 190,
        child: Hero(
          tag: p.design.id,
          child: DesignCard(design: p.design),
        ),
      ),
      const SizedBox(height: 24),
      field('عنوان القالب', p.heading, (v) {
        p.heading = v;
        schedule();
      }),
      field('اسم الجهة • ثابت لكل النسخ', p.fixed, (v) {
        p.fixed = v;
        schedule();
      }),
      field('النص الثابت', p.message, (v) {
        p.message = v;
        schedule();
      }, lines: 3),
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('نسخة للتلوين'),
        subtitle: const Text('حدود سوداء ومساحات بيضاء في زخارف القالب'),
        value: p.coloring,
        onChanged: (v) => change(() => p.coloring = v),
      ),
      if (p.background != null && p.coloring)
        const Text(
          'الخلفية التي استوردتها تحتفظ بألوانها. اختر رسمة خطية للتلوين.',
        ),
      Wrap(
        spacing: 12,
        children: [
          for (final color in [
            0xff29263f,
            0xff49685c,
            0xff8c6448,
            0xff8b5f71,
            0xff9b4b40,
          ])
            IconButton(
              tooltip: 'لون القالب',
              onPressed: () => change(() => p.color = color),
              icon: Icon(
                p.color == color ? Icons.check_circle : Icons.circle,
                color: Color(color),
                size: 32,
              ),
            ),
        ],
      ),
      slider(
        'حجم الاسم',
        p.nameSize,
        8,
        36,
        (v) => change(() => p.nameSize = v),
      ),
      slider(
        'مكان الاسم رأسيًا',
        p.nameY,
        .3,
        .65,
        (v) => change(() => p.nameY = v),
      ),
      if (p.design.photo) ...[
        slider(
          'مكان الصورة أفقيًا',
          p.photoX,
          0,
          .65,
          (v) => change(() => p.photoX = v),
        ),
        slider(
          'مكان الصورة رأسيًا',
          p.photoY,
          .1,
          .5,
          (v) => change(() => p.photoY = v),
        ),
        slider(
          'عرض الصورة',
          p.photoW,
          .1,
          .35,
          (v) => change(() => p.photoW = v),
        ),
        slider(
          'ارتفاع الصورة',
          p.photoH,
          .1,
          .4,
          (v) => change(() => p.photoH = v),
        ),
      ],
      OutlinedButton.icon(
        onPressed: background,
        icon: const Icon(Icons.image_outlined),
        label: const Text('استورد صورة أو صفحة PDF'),
      ),
      if (p.background != null)
        TextButton(
          onPressed: () => change(() => p.background = null),
          child: const Text('استرجاع خلفية القالب'),
        ),
    ],
  );
  void schedule() {
    timer?.cancel();
    timer = Timer(const Duration(milliseconds: 700), save);
  }

  Widget entriesForm() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Wrap(
        spacing: 8,
        children: [
          OutlinedButton.icon(
            onPressed: pasteNames,
            icon: const Icon(Icons.paste),
            label: const Text('لصق قائمة أسماء'),
          ),
          if (p.design.photo)
            OutlinedButton.icon(
              onPressed: images,
              icon: const Icon(Icons.photo_library_outlined),
              label: const Text('اختيار الصور'),
            ),
          TextButton.icon(
            onPressed: () => change(() => p.entries.add(Entry())),
            icon: const Icon(Icons.add),
            label: const Text('أضف نسخة'),
          ),
        ],
      ),
      const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Text('راجع كل اسم بجانب صورته قبل الطباعة.'),
      ),
      for (var i = 0; i < p.entries.length; i++) entryRow(i),
    ],
  );
  Widget entryRow(int i) {
    final e = p.entries[i];
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Row(
            children: [
              if (e.photo != null)
                Padding(
                  padding: const EdgeInsets.only(left: 12),
                  child: Image.memory(
                    e.photo!,
                    width: 56,
                    height: 70,
                    fit: BoxFit.cover,
                  ),
                ),
              Expanded(
                child: Column(
                  children: [
                    field('الاسم ${i + 1}', e.name, (v) {
                      e.name = v;
                      schedule();
                    }),
                    field('تفاصيل النسخة ${i + 1}', e.detail, (v) {
                      e.detail = v;
                      schedule();
                    }),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'حذف النسخة',
                onPressed: p.entries.length < 2
                    ? null
                    : () => change(() => p.entries.removeAt(i)),
                icon: const Icon(Icons.remove_circle_outline),
              ),
            ],
          ),
          if (e.photo != null) ...[
            slider(
              'تكبير الصورة',
              e.zoom,
              1,
              3,
              (v) => change(() => e.zoom = v),
            ),
            slider('توسيط أفقي', e.dx, -1, 1, (v) => change(() => e.dx = v)),
            slider('توسيط رأسي', e.dy, -1, 1, (v) => change(() => e.dy = v)),
          ],
        ],
      ),
    );
  }

  Widget review() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        '${p.entries.length} نسخة • ${p.design.width.toInt()} × ${p.design.height.toInt()} مم',
        style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
      ),
      const SizedBox(height: 16),
      for (var i = 0; i < p.entries.length; i++)
        ListTile(
          leading: p.entries[i].photo == null
              ? const Icon(Icons.person_outline)
              : Image.memory(
                  p.entries[i].photo!,
                  width: 42,
                  height: 48,
                  fit: BoxFit.cover,
                ),
          title: Text(
            p.entries[i].name.isEmpty ? 'بدون اسم' : p.entries[i].name,
          ),
          trailing: Icon(
            p.entries[i].name.isEmpty && !p.blankNames
                ? Icons.warning_amber
                : Icons.check,
            color: p.entries[i].name.isEmpty ? Colors.brown : Colors.green,
          ),
        ),
      SwitchListTile(
        title: const Text('اترك الأسماء للكتابة بالقلم'),
        value: p.blankNames,
        onChanged: (v) => change(() => p.blankNames = v),
      ),
      SwitchListTile(
        title: const Text('إظهار حدود القطع'),
        value: p.cropMarks,
        onChanged: (v) => change(() => p.cropMarks = v),
      ),
      Row(
        children: [
          const Text('تكرار كل نسخة'),
          IconButton(
            tooltip: 'تقليل النسخ',
            onPressed: p.copies > 1 ? () => change(() => p.copies--) : null,
            icon: const Icon(Icons.remove),
          ),
          Text('${p.copies}'),
          IconButton(
            tooltip: 'زيادة النسخ',
            onPressed: p.copies < 20 ? () => change(() => p.copies++) : null,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      const SizedBox(height: 12),
      const Text(
        'اختر «الحجم الفعلي ١٠٠٪» في إعدادات الطابعة. جرّب ورقة قبل طباعة الدفعة.',
      ),
      if (p.design.duplex)
        const Text(
          'للوجهين: جرّب قلب الورقة على الحافة القصيرة. راجع توافق الأمام والخلف قبل طباعة الدفعة.',
        ),
      const SizedBox(height: 18),
      SizedBox(height: 400, child: preview()),
    ],
  );
}
