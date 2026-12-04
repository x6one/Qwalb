import 'package:flutter/material.dart';

/// Brand and layout tokens for قوالب.
/// Ink, coral, ivory, lilac, and clay come from the product plan.
abstract final class QawalibColors {
  static const ink = Color(0xFF29263F);
  static const inkSoft = Color(0xFF4E4968);
  static const coral = Color(0xFFFFAE95);
  static const coralDeep = Color(0xFFE08B74);
  static const ivory = Color(0xFFFAF8F6);
  static const lilac = Color(0xFFEBE8F3);
  static const clay = Color(0xFF9A472E);
  static const white = Color(0xFFFFFFFF);
  static const line = Color(0xFFD9D3C8);
  static const success = Color(0xFF3E6B5A);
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
  static const xl = 32.0;
  static const pill = 999.0;
}

abstract final class QawalibType {
  static const display = 'Kufi';
  static const body = 'Sans';
  static const naskh = 'Naskh';
}

abstract final class QawalibElevation {
  static const card = [
    BoxShadow(
      color: Color(0x1429263F),
      blurRadius: 24,
      offset: Offset(0, 10),
    ),
  ];
  static const sheet = [
    BoxShadow(
      color: Color(0x3329263F),
      blurRadius: 28,
      offset: Offset(0, -6),
    ),
  ];
  static const paper = [
    BoxShadow(
      color: Color(0x1F29263F),
      blurRadius: 16,
      offset: Offset(0, 6),
    ),
  ];
}
