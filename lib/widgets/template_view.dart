import 'package:flutter/material.dart';

import '../model/project.dart';
import '../model/template.dart';
import '../render/compose.dart';
import '../render/ornaments.dart';
import '../render/svg_path.dart';
import '../render/units.dart';
import '../theme/tokens.dart';

class TemplateView extends StatelessWidget {
  final Template template;
  final Project? project;
  final Entry? entry;
  final int pageIndex;
  final bool sample;
  final bool placeholders;
  final bool showOverflow;

  const TemplateView({
    super.key,
    required this.template,
    this.project,
    this.entry,
    this.pageIndex = 0,
    this.sample = false,
    this.placeholders = false,
    this.showOverflow = false,
  });

  @override
  Widget build(BuildContext context) {
    final result = compose(
      template: template,
      project: project,
      pageIndex: pageIndex,
      entry: entry,
      sample: sample,
      placeholders: placeholders,
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth;
        final maxH = constraints.maxHeight.isFinite
            ? constraints.maxHeight
            : maxW * template.height / template.width;
        final aspect = template.width / template.height;
        var width = maxW;
        var height = width / aspect;
        if (height > maxH) {
          height = maxH;
          width = height * aspect;
        }
        final scale = width / (template.width * mmToPt);
        return Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: QawalibColors.ink.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: ClipRect(
              child: SizedBox(
                width: width,
                height: height,
                child: Stack(
                  children: [
                    CustomPaint(
                      size: Size(width, height),
                      painter: _ScenePainter(result.ops, scale),
                    ),
                    for (final op in result.ops.where(
                      (op) => op.kind == 'image' && op.bytes != null,
                    ))
                      Positioned(
                        left: op.x * mmToPt * scale,
                        top: op.y * mmToPt * scale,
                        width: op.w * mmToPt * scale,
                        height: op.h * mmToPt * scale,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(
                            op.radius * mmToPt * scale,
                          ),
                          child: Transform.scale(
                            scale: op.zoom <= 0 ? 1 : op.zoom,
                            alignment: Alignment(op.dx, op.dy),
                            child: Image.memory(
                              op.bytes!,
                              fit: BoxFit.cover,
                              width: op.w * mmToPt * scale,
                              height: op.h * mmToPt * scale,
                              gaplessPlayback: true,
                            ),
                          ),
                        ),
                      ),
                    for (final op in result.ops.where(
                      (op) => op.kind == 'text',
                    ))
                      if (op.text.isNotEmpty)
                        Positioned(
                          left: op.x * mmToPt * scale,
                          top: op.y * mmToPt * scale,
                          width: op.w * mmToPt * scale,
                          height: op.h * mmToPt * scale,
                          child: Align(
                            alignment: Alignment.center,
                            child: Text(
                              op.text,
                              textAlign: textAlignOf(op.align),
                              maxLines: op.maxLines,
                              overflow: TextOverflow.clip,
                              style: TextStyle(
                                fontFamily: fontFamilyName(op.font),
                                fontWeight: op.font == 'Kufi'
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                                fontSize: op.size * scale,
                                height: 1.2,
                                color: op.fill ?? QawalibColors.ink,
                              ),
                            ),
                          ),
                        ),
                    if (showOverflow && result.overflows.isNotEmpty)
                      const Positioned(
                        top: 6,
                        left: 6,
                        child: _OverflowBadge(),
                      ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _OverflowBadge extends StatelessWidget {
  const _OverflowBadge();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        color: QawalibColors.clay,
        borderRadius: BorderRadius.all(Radius.circular(999)),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Text(
          'النص يتجاوز الإطار',
          style: TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontFamily: QawalibType.body,
          ),
        ),
      ),
    );
  }
}

class _ScenePainter extends CustomPainter {
  final List<DrawOp> ops;
  final double scale;
  _ScenePainter(this.ops, this.scale);

  @override
  void paint(Canvas canvas, Size size) {
    for (final op in ops) {
      if (op.kind == 'text') continue;
      switch (op.kind) {
        case 'rect':
        case 'ellipse':
          _paintShape(canvas, op);
        case 'line':
          final paint = Paint()
            ..color = op.stroke ?? QawalibColors.ink
            ..strokeWidth = op.strokeWidth * mmToPt * scale
            ..strokeCap = StrokeCap.round
            ..style = PaintingStyle.stroke;
          canvas.drawLine(
            Offset(op.x * mmToPt * scale, op.y * mmToPt * scale),
            Offset(op.x2 * mmToPt * scale, op.y2 * mmToPt * scale),
            paint,
          );
        case 'ornament':
          _paintOrnament(canvas, op);
        case 'path':
          _paintPath(canvas, op);
        case 'image':
          break;
      }
    }
  }

  void _paintShape(Canvas canvas, DrawOp op) {
    final rect = Rect.fromLTWH(
      op.x * mmToPt * scale,
      op.y * mmToPt * scale,
      op.w * mmToPt * scale,
      op.h * mmToPt * scale,
    );
    final rrect = op.kind == 'ellipse'
        ? RRect.fromRectAndCorners(
            rect,
            topLeft: Radius.elliptical(rect.width / 2, rect.height / 2),
            topRight: Radius.elliptical(rect.width / 2, rect.height / 2),
            bottomLeft: Radius.elliptical(rect.width / 2, rect.height / 2),
            bottomRight: Radius.elliptical(rect.width / 2, rect.height / 2),
          )
        : RRect.fromRectAndRadius(
            rect,
            Radius.circular(op.radius * mmToPt * scale),
          );
    if (op.fill != null) {
      canvas.drawRRect(rrect, Paint()..color = op.fill!);
    }
    if (op.stroke != null && op.strokeWidth > 0) {
      canvas.drawRRect(
        rrect,
        Paint()
          ..color = op.stroke!
          ..style = PaintingStyle.stroke
          ..strokeWidth = op.strokeWidth * mmToPt * scale,
      );
    }
  }

  void _paintPath(Canvas canvas, DrawOp op) {
    final data = op.pathData;
    if (data == null || data.isEmpty || op.w <= 0 || op.h <= 0) return;
    canvas.save();
    canvas.translate(op.x * mmToPt * scale, op.y * mmToPt * scale);
    canvas.scale(op.w * mmToPt * scale / 100, op.h * mmToPt * scale / 100);
    final path = Path();
    for (final command in parseSvgPath(data)) {
      switch (command.op) {
        case 'M':
          path.moveTo(command.n[0], command.n[1]);
        case 'L':
          path.lineTo(command.n[0], command.n[1]);
        case 'C':
          path.cubicTo(
            command.n[0],
            command.n[1],
            command.n[2],
            command.n[3],
            command.n[4],
            command.n[5],
          );
        case 'Q':
          path.quadraticBezierTo(
            command.n[0],
            command.n[1],
            command.n[2],
            command.n[3],
          );
        case 'Z':
          path.close();
      }
    }
    final userStroke = op.strokeWidth / op.w * 100;
    if (op.fill != null) {
      canvas.drawPath(path, Paint()..color = op.fill!);
    }
    if (op.stroke != null && op.strokeWidth > 0) {
      canvas.drawPath(
        path,
        Paint()
          ..color = op.stroke!
          ..style = PaintingStyle.stroke
          ..strokeWidth = userStroke
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round,
      );
    }
    canvas.restore();
  }

  void _paintOrnament(Canvas canvas, DrawOp op) {
    final spec = ornaments[op.ornament] ?? ornaments['star8']!;
    canvas.save();
    canvas.translate(op.x * mmToPt * scale, op.y * mmToPt * scale);
    canvas.scale(op.w * mmToPt * scale / 100, op.h * mmToPt * scale / 100);
    final userStroke = op.w <= 0 ? 1.0 : op.strokeWidth / op.w * 100;
    for (final data in spec.paths) {
      final path = Path()
        ..fillType = spec.evenOdd ? PathFillType.evenOdd : PathFillType.nonZero;
      for (final command in parseSvgPath(data)) {
        switch (command.op) {
          case 'M':
            path.moveTo(command.n[0], command.n[1]);
          case 'L':
            path.lineTo(command.n[0], command.n[1]);
          case 'C':
            path.cubicTo(
              command.n[0],
              command.n[1],
              command.n[2],
              command.n[3],
              command.n[4],
              command.n[5],
            );
          case 'Q':
            path.quadraticBezierTo(
              command.n[0],
              command.n[1],
              command.n[2],
              command.n[3],
            );
          case 'Z':
            path.close();
        }
      }
      final closed = data.contains('Z') || data.contains('z');
      if (op.fill != null && closed) {
        canvas.drawPath(path, Paint()..color = op.fill!);
      }
      final stroke = op.stroke ?? (closed ? null : op.fill);
      if (stroke != null && (op.stroke != null || !closed)) {
        canvas.drawPath(
          path,
          Paint()
            ..color = stroke
            ..style = PaintingStyle.stroke
            ..strokeWidth = userStroke
            ..strokeJoin = StrokeJoin.round
            ..strokeCap = StrokeCap.round,
        );
      }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ScenePainter oldDelegate) => true;
}

class TemplateImageLayer extends StatelessWidget {
  final Template template;
  final Project? project;
  final Entry? entry;
  final int pageIndex;
  final bool sample;
  final bool placeholders;

  const TemplateImageLayer({
    super.key,
    required this.template,
    this.project,
    this.entry,
    this.pageIndex = 0,
    this.sample = false,
    this.placeholders = false,
  });

  @override
  Widget build(BuildContext context) {
    return TemplateView(
      template: template,
      project: project,
      entry: entry,
      pageIndex: pageIndex,
      sample: sample,
      placeholders: placeholders,
      showOverflow: true,
    );
  }
}
