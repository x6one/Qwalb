import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/catalog.dart';
import '../model/project.dart';
import '../model/template.dart';
import '../storage/store.dart';
import '../widgets/motion.dart';
import 'library_page.dart';
import 'projects_page.dart';
import 'settings_screen.dart';
import 'template_detail_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int tab = 0;
  bool loading = true;
  String? error;
  List<Template> templates = [];
  List<Project> projects = [];
  Set<String> favorites = {};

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
        templates = data;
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
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تعذّر حفظ المفضلة')));
    }
  }

  void openTemplate(Template template, String heroTag) {
    Navigator.of(context).push(
      CupertinoPageRoute<void>(
        builder: (_) => TemplateDetailScreen(
          template: template,
          heroTag: heroTag,
          favorite: favorites.contains(template.id),
          onFavorite: () => toggleFavorite(template),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (error != null) {
      return Scaffold(
        body: EmptyPane(
          icon: Icons.cloud_off_outlined,
          title: error!,
          body: 'المكتبة محفوظة داخل التطبيق.',
          action: 'إعادة المحاولة',
          onAction: () {
            setState(() {
              loading = true;
              error = null;
            });
            load();
          },
        ),
      );
    }
    return Scaffold(
      body: IndexedStack(
        index: tab,
        children: [
          LibraryPage(
            templates: templates,
            favorites: favorites,
            favoritesOnly: false,
            loading: loading,
            heroPrefix: 'library',
            onRefresh: load,
            onOpen: (template) => openTemplate(template, 'library-${template.id}'),
            onFavorite: toggleFavorite,
          ),
          ProjectsPage(projects: projects, loading: loading, onRefresh: load, onBrowse: () => setState(() => tab = 0)),
          LibraryPage(
            templates: templates,
            favorites: favorites,
            favoritesOnly: true,
            loading: loading,
            heroPrefix: 'favorite',
            onRefresh: load,
            onOpen: (template) => openTemplate(template, 'favorite-${template.id}'),
            onFavorite: toggleFavorite,
          ),
          const SettingsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (value) {
          HapticFeedback.selectionClick();
          setState(() => tab = value);
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.grid_view_rounded), label: 'المكتبة'),
          NavigationDestination(icon: Icon(Icons.folder_outlined), label: 'مشاريعي'),
          NavigationDestination(icon: Icon(Icons.favorite_border), selectedIcon: Icon(Icons.favorite), label: 'المفضلة'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'الإعدادات'),
        ],
      ),
    );
  }
}
