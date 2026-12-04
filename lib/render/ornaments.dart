import 'svg_path.dart';

class OrnamentSpec {
  final List<String> paths;
  final bool evenOdd;
  const OrnamentSpec(this.paths, {this.evenOdd = false});
}

/// Original vector ornaments drawn for قوالب. Coordinates live in a 100×100 box.
/// Nothing here is traced from a commercial template library.
final ornaments = <String, OrnamentSpec>{
  'star8': OrnamentSpec([starPath(8, 46, 20)]),
  'star6': OrnamentSpec([starPath(6, 46, 22)]),
  'star4': OrnamentSpec([starPath(4, 46, 18)]),
  'crescent': OrnamentSpec([
    '${circlePath(44, 52, 30)}${circlePath(58, 46, 24)}',
  ], evenOdd: true),
  'rosette': OrnamentSpec([
    circlePath(50, 50, 16),
    circlePath(50, 22, 12),
    circlePath(50, 78, 12),
    circlePath(22, 50, 12),
    circlePath(78, 50, 12),
    circlePath(30, 30, 10),
    circlePath(70, 30, 10),
    circlePath(30, 70, 10),
    circlePath(70, 70, 10),
  ]),
  'flower': OrnamentSpec([
    circlePath(50, 28, 14),
    circlePath(72, 42, 14),
    circlePath(64, 68, 14),
    circlePath(36, 68, 14),
    circlePath(28, 42, 14),
    circlePath(50, 50, 8),
  ]),
  'seal': OrnamentSpec([
    '${circlePath(50, 50, 42)}${circlePath(50, 50, 30)}',
    starPath(8, 22, 10),
  ], evenOdd: true),
  'diamond': OrnamentSpec(['M 50 6 L 94 50 L 50 94 L 6 50 Z']),
  'corner': OrnamentSpec([
    'M 8 8 H 46 V 20 H 20 V 46 H 8 Z',
    'M 14 14 H 32 V 22 H 22 V 32 H 14 Z',
  ], evenOdd: true),
  'arch': OrnamentSpec([
    'M 12 88 V 46 C 12 20 88 20 88 46 V 88 H 74 V 50 C 74 34 26 34 26 50 V 88 Z '
        'M 40 88 V 62 C 40 52 60 52 60 62 V 88 Z',
  ], evenOdd: true),
  'lantern': OrnamentSpec([
    'M 46 8 H 54 V 16 H 46 Z',
    'M 38 16 H 62 L 70 28 H 30 Z',
    'M 28 30 H 72 L 66 78 H 34 Z',
    'M 34 78 H 66 L 58 92 H 42 Z',
    'M 50 38 L 58 54 H 42 Z',
  ]),
  'mosque': OrnamentSpec([
    'M 18 92 H 82 V 58 H 18 Z',
    'M 28 58 C 28 34 72 34 72 58 Z',
    'M 40 92 V 70 C 40 60 60 60 60 70 V 92 Z',
    'M 74 92 V 28 H 86 V 92 Z',
    'M 74 28 C 74 16 86 16 86 28 Z',
    circlePath(80, 12, 5),
    'M 76 10 H 84 V 14 H 76 Z',
  ]),
  'leaf': OrnamentSpec([
    'M 50 90 C 50 90 18 70 18 42 C 18 18 50 10 50 10 C 50 10 82 18 82 42 C 82 70 50 90 50 90 Z',
    'M 50 86 C 50 60 50 30 50 16',
  ]),
  'sprig': OrnamentSpec([
    'M 50 92 C 48 70 46 48 50 16',
    'M 50 70 C 30 62 22 48 24 32 C 40 40 48 54 50 70 Z',
    'M 50 54 C 70 46 80 32 76 18 C 62 28 54 42 50 54 Z',
    'M 50 40 C 32 34 26 22 30 12 C 42 20 48 30 50 40 Z',
  ]),
  'sun': OrnamentSpec([
    circlePath(50, 50, 16),
    'M 50 6 V 22 M 50 78 V 94 M 6 50 H 22 M 78 50 H 94 '
        'M 16 16 L 28 28 M 72 72 L 84 84 M 84 16 L 72 28 M 28 72 L 16 84',
  ]),
  'palm': OrnamentSpec([
    'M 46 96 V 48 H 54 V 96 Z',
    'M 50 52 C 50 52 20 40 14 18 C 36 22 48 38 50 52 Z',
    'M 50 52 C 50 52 80 40 86 18 C 64 22 52 38 50 52 Z',
    'M 50 50 C 50 50 28 28 36 8 C 44 22 50 36 50 50 Z',
    'M 50 50 C 50 50 72 28 64 8 C 56 22 50 36 50 50 Z',
    'M 50 48 C 50 48 50 20 50 8 C 58 20 58 36 50 48 Z',
  ]),
  'book': OrnamentSpec([
    'M 12 22 H 50 V 82 H 18 C 14 82 12 78 12 74 Z',
    'M 88 22 H 50 V 82 H 82 C 86 82 88 78 88 74 Z',
    'M 18 30 H 46 M 18 40 H 46 M 54 30 H 82 M 54 40 H 82',
  ]),
  'pencil': OrnamentSpec([
    'M 28 78 L 22 96 L 40 90 L 78 28 L 66 16 Z',
    'M 66 16 L 78 28 L 86 20 L 74 8 Z',
    'M 30 76 L 38 84',
  ]),
  'apple': OrnamentSpec([
    circlePath(50, 58, 28),
    'M 50 32 C 50 18 62 14 66 22',
    'M 48 34 C 36 24 34 16 42 14 C 50 22 50 32 48 34 Z',
  ]),
  'balloon': OrnamentSpec([
    circlePath(50, 38, 26),
    'M 42 62 C 46 74 54 74 58 62 Z',
    'M 50 74 C 50 86 44 90 40 96',
  ]),
  'gift': OrnamentSpec([
    'M 16 42 H 84 V 90 H 16 Z',
    'M 12 30 H 88 V 44 H 12 Z',
    'M 46 30 V 90 H 54 V 30 Z',
    'M 50 30 C 36 30 28 16 36 12 C 48 16 50 30 50 30 Z',
    'M 50 30 C 64 30 72 16 64 12 C 52 16 50 30 50 30 Z',
  ]),
  'ribbon': OrnamentSpec([
    'M 6 38 H 94 L 82 50 L 94 62 H 6 L 18 50 Z',
  ]),
  'wave': OrnamentSpec([
    'M 4 60 C 20 40 30 40 46 60 C 62 80 72 80 96 52',
    'M 4 74 C 20 54 30 54 46 74 C 62 94 72 94 96 66',
  ]),
  'dots': OrnamentSpec([
    circlePath(36, 40, 12),
    circlePath(64, 40, 12),
  ]),
  'tile': OrnamentSpec([
    'M 8 8 H 92 V 92 H 8 Z',
    starPath(8, 34, 14),
  ]),
  'cloud': OrnamentSpec([
    circlePath(34, 58, 16),
    circlePath(52, 46, 20),
    circlePath(70, 58, 16),
    'M 20 64 H 82 V 76 H 20 Z',
  ]),
  'house': OrnamentSpec([
    'M 16 90 V 48 L 50 16 L 84 48 V 90 Z',
    'M 42 90 V 64 H 58 V 90 Z',
    'M 26 58 H 40 V 72 H 26 Z',
    'M 60 58 H 74 V 72 H 60 Z',
  ]),
  'school': OrnamentSpec([
    'M 8 46 L 50 18 L 92 46 L 50 64 Z',
    'M 22 52 V 84 H 78 V 52',
    'M 44 84 V 66 H 56 V 84',
    'M 50 18 V 8 H 62 V 22',
  ]),
  'bunting': OrnamentSpec([
    'M 6 18 H 94',
    'M 16 18 L 28 48 L 40 18 Z',
    'M 40 18 L 52 48 L 64 18 Z',
    'M 64 18 L 76 48 L 88 18 Z',
  ]),
  'cat': OrnamentSpec([
    circlePath(50, 42, 22),
    'M 30 36 L 18 12 L 42 28 Z',
    'M 70 36 L 82 12 L 58 28 Z',
    'M 22 70 C 22 54 78 54 78 78 C 78 96 22 96 22 78 Z',
    circlePath(40, 40, 4),
    circlePath(60, 40, 4),
    'M 50 46 L 44 54 L 56 54 Z',
    'M 74 78 C 96 70 96 48 78 52',
  ]),
  'bird': OrnamentSpec([
    'M 18 58 C 18 40 40 28 58 36 C 78 20 92 34 88 48 C 78 46 66 52 58 58 C 70 64 78 80 62 86 C 40 92 18 80 18 58 Z',
    'M 58 42 L 86 30 L 64 50 Z',
    circlePath(40, 50, 3),
    'M 22 62 L 8 58 L 20 70',
  ]),
  'fish': OrnamentSpec([
    'M 16 50 C 30 28 62 26 82 40 C 90 32 96 36 96 50 C 96 64 90 68 82 60 C 62 74 30 72 16 50 Z',
    'M 16 50 L 4 34 L 4 66 Z',
    circlePath(72, 48, 4),
    'M 40 42 C 48 48 48 52 40 58',
  ]),
  'butterfly': OrnamentSpec([
    'M 46 20 C 20 8 8 36 24 52 C 12 70 28 94 48 74 Z',
    'M 54 20 C 80 8 92 36 76 52 C 88 70 72 94 52 74 Z',
    'M 48 18 H 52 V 86 H 48 Z',
    circlePath(50, 16, 5),
    'M 50 12 C 40 4 36 8 42 14',
    'M 50 12 C 60 4 64 8 58 14',
  ]),
  'frame': OrnamentSpec([
    'M 6 6 H 94 V 94 H 6 Z M 14 14 H 86 V 86 H 14 Z',
  ], evenOdd: true),
};

String ornamentSvg(String id, {String? fill, String? stroke, required double strokeWidth}) {
  final spec = ornaments[id] ?? ornaments['star8']!;
  final paths = spec.paths
      .map(
        (d) =>
            '<path d="$d" fill="${fill ?? 'none'}" stroke="${stroke ?? 'none'}" '
            'stroke-width="${strokeWidth.toStringAsFixed(2)}" '
            'stroke-linejoin="round" stroke-linecap="round" '
            'fill-rule="${spec.evenOdd ? 'evenodd' : 'nonzero'}"/>',
      )
      .join();
  return '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">$paths</svg>';
}
