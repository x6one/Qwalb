import 'package:flutter/material.dart';

import '../model/project.dart';
import '../render/sheet.dart';
import '../render/units.dart';
import '../theme/tokens.dart';
import 'template_view.dart';

class SheetPreview extends StatelessWidget {
  final Project project;
  final bool back;
  const SheetPreview({super.key, required this.project, this.back = false});

  @override
  Widget build(BuildContext context) {
    final template = project.template;
    final plan = planSheet(template.width, template.height);
    final pageIndex = back && template.pages.length > 1 ? 1 : 0;
    final shown = project.entries.take(plan.perPage).take(6).toList();
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = width * plan.pageHeight / plan.pageWidth;
        final scale = width / (plan.pageWidth * mmToPt);
        return SizedBox(
          height: height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: QawalibColors.ink.withValues(alpha: 0.08),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Stack(
              children: [
                for (var i = 0; i < shown.length; i++)
                  Builder(
                    builder: (context) {
                      final place = plan.place(i, mirror: back);
                      return Positioned(
                        left: place.x * mmToPt * scale,
                        top: place.y * mmToPt * scale,
                        width: template.width * mmToPt * scale,
                        height: template.height * mmToPt * scale,
                        child: TemplateView(
                          template: template,
                          project: project,
                          entry: shown[i],
                          pageIndex: pageIndex,
                        ),
                      );
                    },
                  ),
                if (project.cropMarks)
                  CustomPaint(
                    size: Size(width, height),
                    painter: _MarkPainter(plan, shown.length, back, scale),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _MarkPainter extends CustomPainter {
  final Imposition plan;
  final int count;
  final bool back;
  final double scale;
  _MarkPainter(this.plan, this.count, this.back, this.scale);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = QawalibColors.ink
      ..strokeWidth = 0.6
      ..strokeCap = StrokeCap.square;
    for (var i = 0; i < count; i++) {
      for (final mark in plan.place(i, mirror: back).marks) {
        canvas.drawLine(
          Offset(mark.x1 * mmToPt * scale, mark.y1 * mmToPt * scale),
          Offset(mark.x2 * mmToPt * scale, mark.y2 * mmToPt * scale),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MarkPainter oldDelegate) => true;
}
