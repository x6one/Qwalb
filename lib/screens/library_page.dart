import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../model/search.dart';
import '../model/template.dart';
import '../theme/app_theme.dart';
import '../theme/tokens.dart';
import '../widgets/motion.dart';
import '../widgets/template_view.dart';

class LibraryPage extends StatefulWidget {
  final List<Template> templates;
  final Set<String> favorites;
  final bool favoritesOnly;
  final bool loading;
  final String heroPrefix;
  final Future<void> Function() onRefresh;
  final ValueChanged<Template> onOpen;
  final ValueChanged<Template> onFavorite;
  const LibraryPage({
    super.key,
    required this.templates,
    required this.favorites,
    required this.favoritesOnly,
    required this.loading,
    required this.heroPrefix,
    required this.onRefresh,
    required this.onOpen,
    required this.onFavorite,
  });

  @override
  State<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends State<LibraryPage>
    with SingleTickerProviderStateMixin {
  String category = 'الكل';
  String query = '';
  late final AnimationController entrance = AnimationController(
    vsync: this,
    duration: QawalibMotion.entrance,
  );

  @override
  void initState() {
    super.initState();
    if (widget.templates.isNotEmpty) entrance.forward();
  }

  @override
  void didUpdateWidget(covariant LibraryPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.templates.isEmpty &&
        widget.templates.isNotEmpty &&
        entrance.value == 0) {
      entrance.forward();
    }
  }

  @override
  void dispose() {
    entrance.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final source = widget.favoritesOnly
        ? widget.templates.where(
            (template) => widget.favorites.contains(template.id),
          )
        : widget.templates;
    final list = source.where((template) {
      final matchesCategory =
          category == 'الكل' || template.category == category;
      final haystack = searchable(
        '${template.title} ${template.occasion} ${template.category} ${template.tags.join(' ')}',
      );
      return matchesCategory && haystack.contains(searchable(query));
    }).toList();
    final title = widget.favoritesOnly ? 'المفضلة' : 'المكتبة';
    final subtitle = widget.favoritesOnly
        ? 'القوالب التي علّمتها بنجمة.'
        : 'اختر قالبًا، أضف الأسماء، ثم احفظ PDF.';

    return CustomScrollView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      slivers: [
        CupertinoSliverRefreshControl(onRefresh: widget.onRefresh),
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
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(
                context,
              ).textTheme.titleLarge?.copyWith(color: scheme.onSurface),
            ),
            expandedTitleScale: 1.35,
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Text(
              subtitle,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
          ),
        ),
        SliverPersistentHeader(
          pinned: true,
          delegate: _SearchHeader(
            onChanged: (value) => setState(() => query = value),
          ),
        ),
        if (!widget.favoritesOnly)
          SliverToBoxAdapter(
            child: SizedBox(
              height: 56,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
                children: [
                  for (final item in catalogCategories)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 8),
                      child: ChoiceChip(
                        label: Text(item),
                        selected: item == category,
                        labelStyle: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: item == category ? scheme.onPrimary : scheme.onSurface,
                        ),
                        onSelected: (_) => setState(() => category = item),
                      ),
                    ),
                ],
              ),
            ),
          ),
        if (widget.loading)
          const SliverFillRemaining(hasScrollBody: false, child: SkeletonGrid())
        else if (list.isEmpty)
          SliverFillRemaining(
            hasScrollBody: false,
            child: EmptyPane(
              icon: widget.favoritesOnly
                  ? Icons.favorite_border
                  : Icons.search_off_rounded,
              title: widget.favoritesOnly ? 'لا مفضلات بعد' : 'لا نتائج',
              body: widget.favoritesOnly
                  ? 'اضغط القلب على أي قالب ليظهر هنا.'
                  : 'جرّب كلمة أخرى أو أزل التصفية.',
              action: widget.favoritesOnly ? null : 'مسح البحث',
              onAction: widget.favoritesOnly
                  ? null
                  : () => setState(() {
                      query = '';
                      category = 'الكل';
                    }),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
            sliver: SliverLayoutBuilder(
              builder: (context, constraints) {
                final columns = constraints.crossAxisExtent >= 700 ? 3 : 2;
                return SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: columns,
                    mainAxisSpacing: 16,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.7,
                  ),
                  delegate: SliverChildBuilderDelegate((context, index) {
                    final template = list[index];
                    return Entrance(
                      animation: entrance,
                      index: index,
                      child: _TemplateCard(
                        template: template,
                        loved: widget.favorites.contains(template.id),
                        heroTag: '${widget.heroPrefix}-${template.id}',
                        onOpen: () => widget.onOpen(template),
                        onFavorite: () => widget.onFavorite(template),
                      ),
                    );
                  }, childCount: list.length),
                );
              },
            ),
          ),
      ],
    );
  }
}

class _SearchHeader extends SliverPersistentHeaderDelegate {
  final ValueChanged<String> onChanged;
  _SearchHeader({required this.onChanged});

  @override
  double get minExtent => 72;
  @override
  double get maxExtent => 72;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
        child: TextField(
          onChanged: onChanged,
          textInputAction: TextInputAction.search,
          scrollPadding: const EdgeInsets.only(bottom: 96),
          onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
          decoration: const InputDecoration(
            hintText: 'ابحث عن شهادة، بطاقة، دعوة…',
            prefixIcon: Icon(Icons.search),
            isDense: true,
          ),
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _SearchHeader oldDelegate) => false;
}

class _TemplateCard extends StatelessWidget {
  final Template template;
  final bool loved;
  final String heroTag;
  final VoidCallback onOpen;
  final VoidCallback onFavorite;
  const _TemplateCard({
    required this.template,
    required this.loved,
    required this.heroTag,
    required this.onOpen,
    required this.onFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Pressable(
      onTap: onOpen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(QawalibRadius.lg),
                border: Border.all(color: scheme.outlineVariant),
                boxShadow: qawalibShadow(context),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(QawalibRadius.lg),
                child: Stack(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(10, 12, 10, 10),
                      child: Hero(
                        tag: heroTag,
                        child: TemplateView(template: template, sample: true),
                      ),
                    ),
                    PositionedDirectional(
                      top: 2,
                      end: 2,
                      child: IconButton(
                        tooltip: loved ? 'إزالة من المفضلة' : 'أضف إلى المفضلة',
                        onPressed: onFavorite,
                        icon: Icon(
                          loved ? Icons.favorite : Icons.favorite_border,
                        ),
                        color: loved ? scheme.tertiary : scheme.onSurface,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            template.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          Text(
            template.sizeLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
