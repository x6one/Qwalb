import 'dart:math' as math;

class SvgCmd {
  final String op;
  final List<double> n;
  const SvgCmd(this.op, this.n);
}

/// Parses a practical subset of SVG path data: M/m L/l H/h V/v C/c Q/q Z/z.
List<SvgCmd> parseSvgPath(String source) {
  final commands = <SvgCmd>[];
  final tokens = _scan(source);
  var index = 0;
  String? command;
  var cx = 0.0;
  var cy = 0.0;
  var sx = 0.0;
  var sy = 0.0;

  double take() => tokens[index++] as double;

  while (index < tokens.length) {
    if (tokens[index] is String) {
      command = tokens[index] as String;
      index++;
    }
    if (command == null) break;
    if (command == 'Z' || command == 'z') {
      commands.add(const SvgCmd('Z', []));
      cx = sx;
      cy = sy;
      command = null;
      continue;
    }
    final relative = command == command.toLowerCase();
    final op = command.toUpperCase();
    switch (op) {
      case 'M':
        final x = take() + (relative ? cx : 0);
        final y = take() + (relative ? cy : 0);
        commands.add(SvgCmd('M', [x, y]));
        cx = sx = x;
        cy = sy = y;
        command = relative ? 'l' : 'L';
      case 'L':
        final x = take() + (relative ? cx : 0);
        final y = take() + (relative ? cy : 0);
        commands.add(SvgCmd('L', [x, y]));
        cx = x;
        cy = y;
      case 'H':
        final x = take() + (relative ? cx : 0);
        commands.add(SvgCmd('L', [x, cy]));
        cx = x;
      case 'V':
        final y = take() + (relative ? cy : 0);
        commands.add(SvgCmd('L', [cx, y]));
        cy = y;
      case 'C':
        final x1 = take() + (relative ? cx : 0);
        final y1 = take() + (relative ? cy : 0);
        final x2 = take() + (relative ? cx : 0);
        final y2 = take() + (relative ? cy : 0);
        final x = take() + (relative ? cx : 0);
        final y = take() + (relative ? cy : 0);
        commands.add(SvgCmd('C', [x1, y1, x2, y2, x, y]));
        cx = x;
        cy = y;
      case 'Q':
        final x1 = take() + (relative ? cx : 0);
        final y1 = take() + (relative ? cy : 0);
        final x = take() + (relative ? cx : 0);
        final y = take() + (relative ? cy : 0);
        commands.add(SvgCmd('Q', [x1, y1, x, y]));
        cx = x;
        cy = y;
      default:
        return commands;
    }
  }
  return commands;
}

List<Object> _scan(String source) {
  final tokens = <Object>[];
  final pattern = RegExp(
    r'[MmLlHhVvCcQqZz]|[-+]?(?:\d*\.\d+|\d+)(?:[eE][-+]?\d+)?',
  );
  for (final match in pattern.allMatches(source)) {
    final text = match.group(0)!;
    tokens.add(double.tryParse(text) ?? text);
  }
  return tokens;
}

String circlePath(double cx, double cy, double radius) {
  final k = radius * 0.5522847498;
  String n(double value) => value.toStringAsFixed(2);
  return 'M ${n(cx - radius)} ${n(cy)} '
      'C ${n(cx - radius)} ${n(cy - k)} ${n(cx - k)} ${n(cy - radius)} ${n(cx)} ${n(cy - radius)} '
      'C ${n(cx + k)} ${n(cy - radius)} ${n(cx + radius)} ${n(cy - k)} ${n(cx + radius)} ${n(cy)} '
      'C ${n(cx + radius)} ${n(cy + k)} ${n(cx + k)} ${n(cy + radius)} ${n(cx)} ${n(cy + radius)} '
      'C ${n(cx - k)} ${n(cy + radius)} ${n(cx - radius)} ${n(cy + k)} ${n(cx - radius)} ${n(cy)} Z';
}

String starPath(int points, double outer, double inner) {
  final buffer = StringBuffer();
  for (var i = 0; i < points * 2; i++) {
    final radius = i.isEven ? outer : inner;
    final angle = -math.pi / 2 + i * math.pi / points;
    final x = 50 + radius * math.cos(angle);
    final y = 50 + radius * math.sin(angle);
    buffer
      ..write(i == 0 ? 'M ' : 'L ')
      ..write('${x.toStringAsFixed(2)} ${y.toStringAsFixed(2)} ');
  }
  buffer.write('Z');
  return buffer.toString();
}
