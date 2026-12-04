import 'package:flutter/material.dart';

import '../storage/store.dart';
import '../theme/tokens.dart';
import 'home_shell.dart';
import 'onboarding_screen.dart';

class OpeningScreen extends StatefulWidget {
  const OpeningScreen({super.key});

  @override
  State<OpeningScreen> createState() => _OpeningScreenState();
}

class _OpeningScreenState extends State<OpeningScreen> with SingleTickerProviderStateMixin {
  late final AnimationController animation = AnimationController(
    vsync: this,
    duration: QawalibMotion.splash,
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
    final reduce = QawalibMotion.reduce(context);
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = reduce ? 1.0 : animation.value;
        final showVeil = t < 1;
        final fade = 1 - ((t - 0.62) / 0.38).clamp(0.0, 1.0);
        return Stack(
          children: [
            child!,
            if (showVeil)
              IgnorePointer(
                child: Opacity(
                  opacity: fade,
                  child: ColoredBox(
                    color: QawalibColors.ink,
                    child: Center(
                      child: Text(
                        t < 0.28 ? 'ق' : 'قوالب',
                        style: const TextStyle(
                          fontFamily: QawalibType.display,
                          fontWeight: FontWeight.w600,
                          fontSize: 64,
                          height: 1.1,
                          color: QawalibColors.coral,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
      child: const _Gate(),
    );
  }
}

class _Gate extends StatefulWidget {
  const _Gate();

  @override
  State<_Gate> createState() => _GateState();
}

class _GateState extends State<_Gate> {
  bool? seen;

  @override
  void initState() {
    super.initState();
    store.onboardingSeen().then((value) {
      if (mounted) setState(() => seen = value);
    }).catchError((_) {
      if (mounted) setState(() => seen = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    if (seen == null) {
      return const ColoredBox(color: QawalibColors.ink, child: SizedBox.expand());
    }
    if (seen == false) {
      return OnboardingScreen(
        onDone: () async {
          await store.markOnboardingSeen();
          if (mounted) setState(() => seen = true);
        },
      );
    }
    return const HomeShell();
  }
}
