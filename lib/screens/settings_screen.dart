import 'package:flutter/material.dart';

import '../settings/preferences.dart';
import '../build_info.dart';
import '../theme/tokens.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final mode = preferences.themeMode;
    return ListenableBuilder(
      listenable: preferences,
      builder: (context, _) {
        return CustomScrollView(
          slivers: [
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
                  'الإعدادات',
                  style: Theme.of(
                    context,
                  ).textTheme.titleLarge?.copyWith(color: scheme.onSurface),
                ),
                expandedTitleScale: 1.35,
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              sliver: SliverList.list(
                children: [
                  Text(
                    'المظهر',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'يتبع النظام، أو يبقى فاتحًا أو داكنًا. الداكن دافئ وليس عكسًا للفاتح.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<ThemeMode>(
                    segments: const [
                      ButtonSegment(
                        value: ThemeMode.system,
                        label: Text('النظام'),
                      ),
                      ButtonSegment(
                        value: ThemeMode.light,
                        label: Text('فاتح'),
                      ),
                      ButtonSegment(value: ThemeMode.dark, label: Text('داكن')),
                    ],
                    selected: {mode},
                    onSelectionChanged: (value) =>
                        preferences.setThemeMode(value.first),
                  ),
                  const SizedBox(height: 28),
                  Text('اللغة', style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: 8),
                  const _Card(
                    child: ListTile(
                      contentPadding: EdgeInsets.symmetric(horizontal: 16),
                      title: Text('العربية'),
                      subtitle: Text(
                        'واجهة التطبيق عربية من اليمين إلى اليسار.',
                      ),
                      trailing: Icon(Icons.check),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'الخصوصية',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  const _Card(
                    child: Padding(
                      padding: EdgeInsets.all(16),
                      child: Text(
                        'لا حساب، ولا رفع، ولا تتبع. الصور والمشاريع تبقى في ملفات التطبيق على هذا الجهاز. حذف مشروع يزيل ملفاته. التصدير يبدأ حين تطلبه.',
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'عن قوالب',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  _Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      title: const Text('قوالب'),
                      subtitle: Text(
                        'الإصدار $kAppVersionLabel\nاستوديو طباعة عربي يعمل بدون شبكة.',
                      ),
                      isThreeLine: true,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(QawalibRadius.lg),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: child,
    );
  }
}
