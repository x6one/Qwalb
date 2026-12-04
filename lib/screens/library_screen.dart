import 'dart:convert';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/catalog.dart';
import '../model/project.dart';
import '../model/search.dart';
import '../model/template.dart';
import '../storage/store.dart';
import '../theme/tokens.dart';
import '../widgets/template_view.dart';
import 'editor_screen.dart';

class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key});

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  List<Template> catalog = [];
  List<Project> projects = [];
  Set<String> favorites = {};
  int tab = 0;
  String category = 'الكل';
  String query = '';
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
      final data = await loadCatalog();
      final saved = await store.list();
      final ids = await store.favorites();
      if (!mounted) return;
      setState(() {
        catalog = data;
        projects = saved;
        favorites = ids;
        loading = false;
        error = null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        loading = false;
        error = 'تعذّر فتح المكتبة. حاول مرة أخرى.';
      });
    }
  }

  Future<void> toggleFavorite(Template template) async {
    HapticFeedback.selectionClick();
    setState(() {
      if (!favorites.add(template.id)) favorites.remove(template.id);
    });
    try {
      await store.saveFavorites(favorites);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('تعذّر حفظ المفضلة')),
      );
    }
  }

  Future<void> openProject(Project project) async {
    await store.hydrate(project);
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EditorScreen(project: project)),
    );
    await load();
  }

  void showTemplate(Template template) {
    HapticFeedback.selectionClick();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(
                  height: 220,
                  child: TemplateView(template: template, sample: true),
                ),
                const SizedBox(height: 12),
                Text(template.title, style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(
                  '${template.category}  ·  ${template.sizeLabel}${template.duplex ? '  ·  وجهان' : ''}',
                  style: const TextStyle(color: QawalibColors.inkSoft),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  children: [
                    for (final tag in template.tags.take(4))
                      Chip(label: Text(tag), visualDensity: VisualDensity.compact),
                  ],
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () {
                    Navigator.pop(context);
                    openProject(Project.create(template));
                  },
                  child: const Text('استخدم القالب'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final list = catalog.where((template) {
      final matchesCategory = category == 'الكل' || template.category == category;
      final matchesFavorite = !onlyFavorites || favorites.contains(template.id);
      final haystack = searchable(
        '${template.title} ${template.occasion} ${template.category} ${template.tags.join(' ')}',
      );
      return matchesCategory && matchesFavorite && haystack.contains(searchable(query));
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('قوالب'),
        actions: [
          IconButton(
            tooltip: 'عن التطبيق',
            onPressed: () => showAboutDialog(
              context: context,
              applicationName: 'قوالب',
              applicationVersion: '0.2.0',
              children: const [
                Text(
                  'التصميم والطباعة على جهازك. الصور والمشاريع تُحفظ محليًا، ولا يوجد حساب أو رفع.',
                ),
              ],
            ),
            icon: const Icon(Icons.info_outline),
          ),
        ],
      ),
      body: loading
          ? const _LoadingLibrary()
          : error != null
          ? _Message(
              title: error!,
              action: 'حاول مجددًا',
              onPressed: () {
                setState(() {
                  loading = true;
                  error = null;
                });
                load();
              },
            )
          : tab == 1
          ? _Projects(projects: projects, onOpen: openProject, onChanged: load)
          : CustomScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              slivers: [
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, 4, 20, 12),
                    child: Text(
                      'وش ودّك تطبع اليوم؟',
                      style: TextStyle(
                        fontFamily: QawalibType.display,
                        fontWeight: FontWeight.w700,
                        fontSize: 26,
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: TextField(
                      onChanged: (value) => setState(() => query = value),
                      textInputAction: TextInputAction.search,
                      decoration: const InputDecoration(
                        hintText: 'ابحث عن شهادة، بطاقة، توزيعة…',
                        prefixIcon: Icon(Icons.search),
                      ),
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: SizedBox(
                    height: 64,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                      children: [
                        for (final item in catalogCategories)
                          Padding(
                            padding: const EdgeInsets.only(left: 8),
                            child: ChoiceChip(
                              label: Text(item),
                              selected: item == category,
                              onSelected: (_) {
                                HapticFeedback.selectionClick();
                                setState(() => category = item);
                              },
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
                    child: Row(
                      children: [
                        Text(
                          '${list.length} تصميم',
                          style: const TextStyle(color: QawalibColors.inkSoft),
                        ),
                        const Spacer(),
                        FilterChip(
                          label: const Text('المفضلة'),
                          selected: onlyFavorites,
                          onSelected: (value) {
                            HapticFeedback.selectionClick();
                            setState(() => onlyFavorites = value);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                if (list.isEmpty)
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: _Message(
                      title: 'ما لقينا قالبًا بهذا البحث.',
                      action: 'امسح التصفية',
                      onPressed: () => setState(() {
                        query = '';
                        category = 'الكل';
                        onlyFavorites = false;
                      }),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                    sliver: SliverLayoutBuilder(
                      builder: (context, constraints) {
                        final columns = (constraints.crossAxisExtent / 180)
                            .floor()
                            .clamp(2, 4);
                        return SliverGrid(
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: columns,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 16,
                            childAspectRatio: 0.72,
                          ),
                          delegate: SliverChildBuilderDelegate((context, index) {
                            final template = list[index];
                            final loved = favorites.contains(template.id);
                            return _TemplateCard(
                              template: template,
                              loved: loved,
                              onOpen: () => showTemplate(template),
                              onFavorite: () => toggleFavorite(template),
                            );
                          }, childCount: list.length),
                        );
                      },
                    ),
                  ),
              ],
            ),
      floatingActionButton: tab == 0
          ? FloatingActionButton.extended(
              onPressed: () {
                HapticFeedback.lightImpact();
                openProject(Project.create(Template.blank()));
              },
              backgroundColor: QawalibColors.ink,
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add),
              label: const Text('تصميم جديد'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (value) {
          HapticFeedback.selectionClick();
          setState(() => tab = value);
        },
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
}

class _TemplateCard extends StatelessWidget {
  final Template template;
  final bool loved;
  final VoidCallback onOpen;
  final VoidCallback onFavorite;
  const _TemplateCard({
    required this.template,
    required this.loved,
    required this.onOpen,
    required this.onFavorite,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onOpen,
      borderRadius: BorderRadius.circular(QawalibRadius.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Material(
              color: QawalibColors.white,
              borderRadius: BorderRadius.circular(QawalibRadius.lg),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: QawalibColors.lilac),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
                    child: TemplateView(template: template, sample: true),
                  ),
                  Positioned(
                    left: 0,
                    top: 0,
                    child: IconButton(
                      tooltip: 'المفضلة',
                      onPressed: onFavorite,
                      icon: Icon(loved ? Icons.favorite : Icons.favorite_border),
                      color: loved ? QawalibColors.clay : QawalibColors.ink,
                    ),
                  ),
                  if (template.lineArt)
                    const Positioned(
                      right: 8,
                      bottom: 8,
                      child: _Tag(label: 'تلوين'),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            template.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          Text(
            template.sizeLabel,
            style: const TextStyle(fontSize: 12, color: QawalibColors.inkSoft),
          ),
        ],
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  final String label;
  const _Tag({required this.label});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: QawalibColors.ink,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        child: Text(
          label,
          style: const TextStyle(color: Colors.white, fontSize: 11),
        ),
      ),
    );
  }
}

class _Projects extends StatelessWidget {
  final List<Project> projects;
  final ValueChanged<Project> onOpen;
  final Future<void> Function() onChanged;
  const _Projects({
    required this.projects,
    required this.onOpen,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (projects.isEmpty) {
      return const _Message(
        title: 'ما عندك مشاريع بعد.',
        body: 'اختر قالبًا من المكتبة، ونلقاه محفوظًا هنا.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
      itemCount: projects.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final project = projects[index];
        return Material(
          color: QawalibColors.white,
          borderRadius: BorderRadius.circular(QawalibRadius.md),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            leading: SizedBox(
              width: 52,
              height: 52,
              child: TemplateView(template: project.template, project: project, sample: true),
            ),
            title: Text(project.heading),
            subtitle: Text('${project.entries.length} نسخة · ${project.template.category}'),
            onTap: () => onOpen(project),
            trailing: PopupMenuButton<String>(
              onSelected: (value) async {
                if (value == 'backup') {
                  await FilePicker.platform.saveFile(
                    dialogTitle: 'حفظ نسخة المشروع',
                    fileName: 'qawalib-${project.id}.json',
                    bytes: Uint8List.fromList(utf8.encode(jsonEncode(project.toJson()))),
                  );
                } else {
                  final confirmed = await showDialog<bool>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('حذف المشروع؟'),
                      content: const Text('احفظ نسخة منه قبل الحذف إذا تحتاج ترجع له.'),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext, false),
                          child: const Text('إلغاء'),
                        ),
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext, true),
                          child: const Text('حذف'),
                        ),
                      ],
                    ),
                  );
                  if (confirmed == true) {
                    await store.remove(project.id);
                    await onChanged();
                  }
                }
              },
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'backup', child: Text('نسخة احتياطية')),
                PopupMenuItem(value: 'delete', child: Text('حذف')),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _LoadingLibrary extends StatelessWidget {
  const _LoadingLibrary();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'نفتح المكتبة…',
            style: TextStyle(
              fontFamily: QawalibType.display,
              fontWeight: FontWeight.w700,
              fontSize: 22,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.8,
              children: List.generate(
                4,
                (_) => const DecoratedBox(
                  decoration: BoxDecoration(
                    color: QawalibColors.lilac,
                    borderRadius: BorderRadius.all(Radius.circular(24)),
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

class _Message extends StatelessWidget {
  final String title;
  final String? body;
  final String? action;
  final VoidCallback? onPressed;
  const _Message({required this.title, this.body, this.action, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_awesome, color: QawalibColors.coralDeep, size: 36),
            const SizedBox(height: 12),
            Text(title, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleMedium),
            if (body != null) ...[
              const SizedBox(height: 6),
              Text(body!, textAlign: TextAlign.center, style: const TextStyle(color: QawalibColors.inkSoft)),
            ],
            if (action != null) ...[
              const SizedBox(height: 12),
              TextButton(onPressed: onPressed, child: Text(action!)),
            ],
          ],
        ),
      ),
    );
  }
}
