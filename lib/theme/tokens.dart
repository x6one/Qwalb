import 'package:flutter/material.dart';

/// Warm, low-glare palette. Coral is an accent, not a fill for large surfaces.
abstract final class QawalibColors {
  static const ink = Color(0xFF2A2738);
  static const inkSoft = Color(0xFF5C576C);
  static const coral = Color(0xFFE7A894);
  static const coralDeep = Color(0xFFC4846E);
  static const ivory = Color(0xFFF3EFE8);
  static const ivoryRaised = Color(0xFFF8F5F0);
  static const lilac = Color(0xFFE7E2F0);
  static const clay = Color(0xFF9A472E);
  static const line = Color(0xFFE2DBD1);
  static const success = Color(0xFF3E6B5A);

  static const darkBg = Color(0xFF1C1A22);
  static const darkRaised = Color(0xFF26232E);
  static const darkInk = Color(0xFFF3EEE6);
  static const darkMuted = Color(0xFFB7B1C2);
  static const darkLine = Color(0xFF3C3846);
  static const darkCoral = Color(0xFFE7B2A0);
}

abstract final class QawalibSpace {
  static const xxs = 4.0;
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const xxl = 40.0;
}

abstract final class QawalibRadius {
  static const sm = 12.0;
  static const md = 18.0;
  static const lg = 24.0;
  static const xl = 28.0;
  static const pill = 999.0;
}

abstract final class QawalibType {
  static const display = 'Readex';
  static const body = 'Plex';
  static const kufi = 'Kufi';
  static const naskh = 'Naskh';
}

abstract final class QawalibMotion {
  static const fast = Duration(milliseconds: 180);
  static const medium = Duration(milliseconds: 320);
  static const entrance = Duration(milliseconds: 640);
  static const splash = Duration(milliseconds: 900);

  static bool reduce(BuildContext context) => MediaQuery.disableAnimationsOf(context);

  static Duration of(BuildContext context, Duration duration) =>
      reduce(context) ? Duration.zero : duration;
}
