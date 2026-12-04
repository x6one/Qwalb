import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/tokens.dart';

class OnboardingScreen extends StatelessWidget {
  final Future<void> Function() onDone;
  const OnboardingScreen({super.key, required this.onDone});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: QawalibColors.ivory,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 28, 24, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('قوالب', style: Theme.of(context).textTheme.headlineLarge),
              const SizedBox(height: 8),
              const Text(
                'صورك وأسماؤك، جاهزة للطباعة. كل شيء يبقى على جهازك.',
                style: TextStyle(
                  fontSize: 16,
                  height: 1.6,
                  color: QawalibColors.inkSoft,
                ),
              ),
              const SizedBox(height: 28),
              const _Step(
                index: '١',
                title: 'اختر قالبًا',
                body: 'شهادات، بطاقات، دعوات، وأوراق تلوين بالخطوط.',
              ),
              const _Step(
                index: '٢',
                title: 'أضف الأسماء والصور',
                body: 'الصق قائمة، أو اختر الصور دفعة واحدة.',
              ),
              const _Step(
                index: '٣',
                title: 'احفظ PDF',
                body: 'المقاس بالمليمتر، وعلامات قص حقيقية للطباعة.',
              ),
              const Spacer(),
              FilledButton(
                onPressed: () {
                  HapticFeedback.lightImpact();
                  onDone();
                },
                child: const Text('ابدأ'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Step extends StatelessWidget {
  final String index;
  final String title;
  final String body;
  const _Step({required this.index, required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: QawalibColors.coral,
              shape: BoxShape.circle,
            ),
            child: Text(
              index,
              style: const TextStyle(
                fontFamily: QawalibType.display,
                fontWeight: FontWeight.w700,
                fontSize: 18,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(
                  body,
                  style: const TextStyle(
                    height: 1.5,
                    color: QawalibColors.inkSoft,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
