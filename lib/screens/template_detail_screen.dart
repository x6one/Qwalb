import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../model/project.dart';
import '../model/template.dart';
import '../theme/tokens.dart';
import '../widgets/template_view.dart';
import 'editor_screen.dart';

class TemplateDetailScreen extends StatefulWidget {
  final Template template;
  final String heroTag;
  final bool favorite;
  final VoidCallback onFavorite;
  const TemplateDetailScreen({
    super.key,
    required this.template,
    required this.heroTag,
    required this.favorite,
    required this.onFavorite,
  });

  @override
  State<TemplateDetailScreen> createState() => _TemplateDetailScreenState();
}

class _TemplateDetailScreenState extends State<TemplateDetailScreen> {
  late bool favorite = widget.favorite;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final template = widget.template;
    return Scaffold(
      appBar: AppBar(
        title: const Text('القالب'),
        actions: [
          IconButton(
            tooltip: favorite ? 'إزالة من المفضلة' : 'أضف إلى المفضلة',
            onPressed: () {
              HapticFeedback.selectionClick();
              setState(() => favorite = !favorite);
              widget.onFavorite();
            },
            icon: Icon(favorite ? Icons.favorite : Icons.favorite_border),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.surfaceContainerHighest.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(QawalibRadius.xl),
              ),
              child: SizedBox(
                height: 280,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Hero(
                    tag: widget.heroTag,
                    child: TemplateView(template: widget.template, sample: true),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(template.title, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 6),
            Text(
              '${template.category}  ·  ${template.sizeLabel}${template.duplex ? '  ·  وجهان' : ''}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final tag in template.tags.take(6))
                  Chip(label: Text(tag), visualDensity: VisualDensity.compact),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              template.lineArt
                  ? 'ورقة خطوط للطباعة ثم التلوين بالقلم. لا تلوين بالإصبع داخل التطبيق.'
                  : 'عدّل العنوان والأسماء والصور، ثم صدّر PDF بالمقاس الحقيقي.',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(height: 8),
            _Fact(icon: Icons.straighten, label: template.sizeLabel),
            if (template.photo) const _Fact(icon: Icons.photo_outlined, label: 'يقبل صورة'),
            if (template.duplex) const _Fact(icon: Icons.flip, label: 'وجهان'),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton(
            onPressed: () {
              HapticFeedback.lightImpact();
              Navigator.of(context).push(
                CupertinoPageRoute<void>(
                  builder: (_) => EditorScreen(project: Project.create(template), heroTag: widget.heroTag),
                ),
              );
            },
            child: const Text('استخدم القالب'),
          ),
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Fact({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Theme.of(context).colorScheme.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(child: Text(label, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
