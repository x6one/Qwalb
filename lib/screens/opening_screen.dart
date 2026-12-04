import 'package:flutter/material.dart';

import '../storage/store.dart';
import '../theme/tokens.dart';
import 'library_screen.dart';
import 'onboarding_screen.dart';

class OpeningScreen extends StatefulWidget {
  const OpeningScreen({super.key});

  @override
  State<OpeningScreen> createState() => _OpeningScreenState();
}

class _OpeningScreenState extends State<OpeningScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController animation = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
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
    final reduce = MediaQuery.disableAnimationsOf(context);
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = animation.value;
        final showVeil = !reduce && t < 1;
        final reveal = ((t - 0.25) / 0.4).clamp(0.0, 1.0);
        final fade = 1 - ((t - 0.65) / 0.35).clamp(0.0, 1.0);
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
                      child: Transform.scale(
                        scale: 1 - (t > 0.65 ? (t - 0.65) / 0.35 * 0.08 : 0),
                        child: ClipRect(
                          child: Align(
                            alignment: Alignment.centerRight,
                            widthFactor: t < 0.25 ? 1 : reveal,
                            child: Text(
                              t < 0.25 ? 'ق' : 'قوالب',
                              style: const TextStyle(
                                fontFamily: QawalibType.display,
                                fontWeight: FontWeight.w700,
                                fontSize: 72,
                                color: QawalibColors.coral,
                                height: 1,
                              ),
                            ),
                          ),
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
      return const ColoredBox(
        color: QawalibColors.ink,
        child: SizedBox.expand(),
      );
    }
    if (seen == false) {
      return OnboardingScreen(
        onDone: () async {
          await store.markOnboardingSeen();
          if (mounted) setState(() => seen = true);
        },
      );
    }
    return const LibraryScreen();
  }
}
