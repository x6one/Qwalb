import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/tokens.dart';

class OnboardingScreen extends StatefulWidget {
  final Future<void> Function() onDone;
  const OnboardingScreen({super.key, required this.onDone});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final controller = PageController();
  int page = 0;

  static const pages = [
    (
      icon: Icons.grid_view_rounded,
      title: 'اختر قالبًا',
      body: 'شخصيات بصورة طفلك، جواز مدرسي وإطار رسمي، كلها على جهازك.',
    ),
    (
      icon: Icons.people_alt_outlined,
      title: 'أضف الأسماء والصور',
      body: 'الصق قائمة، أو اختر الصور دفعة واحدة، وراجع كل نسخة.',
    ),
    (
      icon: Icons.picture_as_pdf_outlined,
      title: 'احفظ PDF بالمقاس',
      body: 'المعاينة هي الطباعة. علامات القص جاهزة للورق.',
    ),
  ];

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> finish() async {
    HapticFeedback.lightImpact();
    await widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final last = page == pages.length - 1;
    return Scaffold(
      backgroundColor: scheme.surface,
      body: DefaultTextStyle.merge(
        style: TextStyle(color: scheme.onSurface, fontFamily: QawalibType.body),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 16),
            child: Column(
              children: [
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(
                    onPressed: finish,
                    child: const Text('تخطّي'),
                  ),
                ),
                Expanded(
                  child: PageView.builder(
                    controller: controller,
                    itemCount: pages.length,
                    onPageChanged: (value) => setState(() => page = value),
                    itemBuilder: (context, index) {
                      final item = pages[index];
                      return ListView(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        children: [
                          Container(
                            width: 96,
                            height: 96,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: scheme.secondary.withValues(alpha: 0.45),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              item.icon,
                              size: 40,
                              color: scheme.onSurface,
                            ),
                          ),
                          const SizedBox(height: 28),
                          Text(
                            item.title,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.headlineMedium
                                ?.copyWith(color: scheme.onSurface),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            item.body,
                            textAlign: TextAlign.center,
                            style: Theme.of(context).textTheme.bodyLarge
                                ?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var i = 0; i < pages.length; i++)
                      AnimatedContainer(
                        duration: QawalibMotion.of(context, QawalibMotion.fast),
                        width: i == page ? 22 : 8,
                        height: 8,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: i == page ? scheme.primary : scheme.outline,
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      if (last) {
                        finish();
                      } else {
                        controller.nextPage(
                          duration: QawalibMotion.of(
                            context,
                            QawalibMotion.medium,
                          ),
                          curve: Curves.easeOutCubic,
                        );
                      }
                    },
                    child: Text(last ? 'ابدأ' : 'التالي'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
