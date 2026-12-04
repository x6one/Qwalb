import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../model/project.dart';
import '../storage/store.dart';
import '../theme/tokens.dart';
import '../widgets/motion.dart';
import '../widgets/template_view.dart';
import 'editor_screen.dart';

class ProjectsPage extends StatelessWidget {
  final List<Project> projects;
  final bool loading;
  final Future<void> Function() onRefresh;
  final VoidCallback onBrowse;
  const ProjectsPage({
    super.key,
    required this.projects,
    required this.loading,
    required this.onRefresh,
    required this.onBrowse,
  });

  Future<void> _open(BuildContext context, Project project) async {
    await store.hydrate(project);
    if (!context.mounted) return;
    await Navigator.of(context).push(
      CupertinoPageRoute<void>(
        builder: (_) =>
            EditorScreen(project: project, heroTag: 'project-${project.id}'),
      ),
    );
    await onRefresh();
  }

  Future<void> _rename(BuildContext context, Project project) async {
    final controller = TextEditingController(text: project.heading);
    final next = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('اسم المشروع'),
        content: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          physics: const AlwaysScrollableScrollPhysics(),
          child: TextField(
            controller: controller,
            autofocus: true,
            scrollPadding: const EdgeInsets.only(bottom: 96),
            onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
            decoration: const InputDecoration(labelText: 'العنوان'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
    if (next == null || next.isEmpty) return;
    project.heading = next;
    await store.save(project);
    await onRefresh();
  }

  Future<void> _delete(BuildContext context, Project project) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('حذف المشروع؟'),
        content: const Text('يُحذف من الجهاز مع صوره. لا يمكن التراجع.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    HapticFeedback.mediumImpact();
    await store.remove(project.id);
    await onRefresh();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      slivers: [
        CupertinoSliverRefreshControl(onRefresh: onRefresh),
        SliverAppBar(
          pinned: true,
          expandedHeight: 112,
          backgroundColor: scheme.surface,
          flexibleSpace: FlexibleSpaceBar(
            titlePadding: const EdgeInsetsDirectional.only(
              start: 20,
              bottom: 12,
            ),
            title: Text(
              'مشاريعي',
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(color: scheme.onSurface),
            ),
            expandedTitleScale: 1.35,
          ),
        ),
        if (loading)
          const SliverFillRemaining(hasScrollBody: false, child: SkeletonGrid())
        else if (projects.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyPane(
              icon: Icons.folder_open_outlined,
              title: 'لا مشاريع بعد',
              body: 'حين تستخدم قالبًا يُحفظ هنا تلقائيًا.',
              action: 'تصفح المكتبة',
              onAction: onBrowse,
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            sliver: SliverList.separated(
              itemCount: projects.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final project = projects[index];
                return Material(
                  color: scheme.surfaceContainerHigh,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(QawalibRadius.lg),
                    side: BorderSide(color: scheme.outlineVariant),
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    leading: SizedBox(
                      width: 56,
                      height: 56,
                      child: Hero(
                        tag: 'project-${project.id}',
                        child: TemplateView(
                          template: project.template,
                          project: project,
                          sample: true,
                        ),
                      ),
                    ),
                    title: Text(
                      project.heading,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '${project.entries.length} نسخة · ${project.template.category}',
                    ),
                    onTap: () => _open(context, project),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) async {
                        switch (value) {
                          case 'rename':
                            await _rename(context, project);
                          case 'duplicate':
                            HapticFeedback.selectionClick();
                            await store.duplicate(project);
                            await onRefresh();
                          case 'delete':
                            await _delete(context, project);
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: 'rename',
                          child: Text('إعادة تسمية'),
                        ),
                        PopupMenuItem(value: 'duplicate', child: Text('نسخ')),
                        PopupMenuItem(value: 'delete', child: Text('حذف')),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
      ],
    );
  }
}
