import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../model/project.dart';
import 'compose.dart';
import 'ornaments.dart';
import 'sheet.dart';
import 'units.dart';

class Documents {
  static Future<Uint8List> build(Project project) async {
    final fonts = await _PdfFonts.load();
    final doc = pw.Document();
    final template = project.template;
    final plan = planSheet(template.width, template.height);
    final format = PdfPageFormat(
      plan.pageWidth * mmToPt,
      plan.pageHeight * mmToPt,
    );
    final entries = [
      for (final entry in project.entries)
        for (var copy = 0; copy < project.copies; copy++) entry,
    ];
    if (entries.isEmpty) {
      doc.addPage(pw.Page(pageFormat: format, build: (_) => pw.SizedBox()));
      return doc.save();
    }
    final sides = template.duplex ? 2 : 1;
    for (var start = 0; start < entries.length; start += plan.perPage) {
      final chunk = entries.skip(start).take(plan.perPage).toList();
      for (var side = 0; side < sides; side++) {
        final back = side == 1;
        final pageIndex = back && template.pages.length > 1 ? 1 : 0;
        doc.addPage(
          pw.Page(
            pageFormat: format,
            margin: pw.EdgeInsets.zero,
            theme: pw.ThemeData.withFont(
              base: fonts.naskh,
              bold: fonts.naskhBold,
            ),
            build: (_) => pw.Stack(
              children: [
                for (var i = 0; i < chunk.length; i++)
                  _tile(
                    project,
                    chunk[i],
                    pageIndex,
                    plan.place(i, mirror: back),
                    fonts,
                  ),
                if (project.cropMarks)
                  for (var i = 0; i < chunk.length; i++)
                    for (final mark in plan.place(i, mirror: back).marks)
                      _mark(mark),
              ],
            ),
          ),
        );
      }
    }
    return doc.save();
  }

  static pw.Widget _tile(
    Project project,
    Entry entry,
    int pageIndex,
    TilePlacement placement,
    _PdfFonts fonts,
  ) {
    final result = compose(
      template: project.template,
      project: project,
      pageIndex: pageIndex,
      entry: entry,
    );
    return pw.Positioned(
      left: placement.x * mmToPt,
      top: placement.y * mmToPt,
      child: pw.SizedBox(
        width: project.template.width * mmToPt,
        height: project.template.height * mmToPt,
        child: pw.Stack(
          children: [for (final op in result.ops) _op(op, fonts)],
        ),
      ),
    );
  }

  static pw.Widget _op(DrawOp op, _PdfFonts fonts) {
    switch (op.kind) {
      case 'rect':
      case 'ellipse':
        return pw.Positioned(
          left: op.x * mmToPt,
          top: op.y * mmToPt,
          child: pw.Container(
            width: op.w * mmToPt,
            height: op.h * mmToPt,
            decoration: pw.BoxDecoration(
              color: op.fill == null ? null : _pdf(op.fill!),
              borderRadius: op.kind == 'ellipse'
                  ? pw.BorderRadius.all(
                      pw.Radius.elliptical(
                        op.w * mmToPt / 2,
                        op.h * mmToPt / 2,
                      ),
                    )
                  : pw.BorderRadius.circular(op.radius * mmToPt),
              border: op.stroke == null
                  ? null
                  : pw.Border.all(
                      color: _pdf(op.stroke!),
                      width: op.strokeWidth * mmToPt,
                    ),
            ),
          ),
        );
      case 'line':
        final horizontal = (op.y2 - op.y).abs() <= (op.x2 - op.x).abs();
        final left =
            (horizontal ? (op.x < op.x2 ? op.x : op.x2) : op.x) * mmToPt;
        final top =
            (horizontal ? op.y : (op.y < op.y2 ? op.y : op.y2)) * mmToPt;
        final length =
            (horizontal ? (op.x2 - op.x).abs() : (op.y2 - op.y).abs()) * mmToPt;
        final thickness = op.strokeWidth * mmToPt < 0.3
            ? 0.3
            : op.strokeWidth * mmToPt;
        return pw.Positioned(
          left: left,
          top: top - (horizontal ? thickness / 2 : 0),
          child: pw.Container(
            width: horizontal ? length : thickness,
            height: horizontal ? thickness : length,
            color: _pdf(op.stroke ?? const Color(0xFF29263F)),
          ),
        );
      case 'path':
        final svg =
            '''
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">
  <path d="${op.pathData ?? ''}" fill="${op.fill == null ? 'none' : _hex(op.fill!)}" stroke="${op.stroke == null ? 'none' : _hex(op.stroke!)}" stroke-width="${op.w <= 0 ? 1 : op.strokeWidth / op.w * 100}" stroke-linejoin="round" stroke-linecap="round"/>
</svg>
''';
        return pw.Positioned(
          left: op.x * mmToPt,
          top: op.y * mmToPt,
          child: pw.SvgImage(
            svg: svg,
            width: op.w * mmToPt,
            height: op.h * mmToPt,
          ),
        );
      case 'ornament':
        final strokeMm = op.strokeWidth;
        final userStroke = op.w <= 0 ? 1.0 : strokeMm / op.w * 100;
        final svg = ornamentSvg(
          op.ornament ?? 'star8',
          fill: op.fill == null ? null : _hex(op.fill!),
          stroke: op.stroke == null ? null : _hex(op.stroke!),
          strokeWidth: userStroke,
        );
        return pw.Positioned(
          left: op.x * mmToPt,
          top: op.y * mmToPt,
          child: pw.SvgImage(
            svg: svg,
            width: op.w * mmToPt,
            height: op.h * mmToPt,
          ),
        );
      case 'text':
        if (op.text.isEmpty) return pw.SizedBox();
        return pw.Positioned(
          left: op.x * mmToPt,
          top: op.y * mmToPt,
          child: pw.SizedBox(
            width: op.w * mmToPt,
            height: op.h * mmToPt,
            child: pw.Align(
              alignment: pw.Alignment.center,
              child: pw.Directionality(
                textDirection: pw.TextDirection.rtl,
                child: pw.Text(
                  op.text,
                  textAlign: _align(op.align),
                  maxLines: op.maxLines,
                  style: pw.TextStyle(
                    font: fonts.pick(op.font, bold: op.font == 'Kufi'),
                    fontSize: op.size,
                    color: op.fill == null ? PdfColors.black : _pdf(op.fill!),
                    height: 1.2,
                  ),
                ),
              ),
            ),
          ),
        );
      case 'image':
        if (op.bytes == null) return pw.SizedBox();
        return pw.Positioned(
          left: op.x * mmToPt,
          top: op.y * mmToPt,
          child: pw.ClipRRect(
            horizontalRadius: op.radius * mmToPt,
            verticalRadius: op.radius * mmToPt,
            child: pw.SizedBox(
              width: op.w * mmToPt,
              height: op.h * mmToPt,
              child: pw.Transform.scale(
                scale: op.zoom <= 0 ? 1 : op.zoom,
                alignment: pw.Alignment(op.dx, op.dy),
                child: pw.Image(
                  pw.MemoryImage(op.bytes!),
                  fit: pw.BoxFit.cover,
                  width: op.w * mmToPt,
                  height: op.h * mmToPt,
                ),
              ),
            ),
          ),
        );
      default:
        return pw.SizedBox();
    }
  }

  static pw.Widget _mark(CropMark mark) {
    final left = (mark.x1 < mark.x2 ? mark.x1 : mark.x2) * mmToPt;
    final top = (mark.y1 < mark.y2 ? mark.y1 : mark.y2) * mmToPt;
    final width = (mark.x2 - mark.x1).abs() * mmToPt;
    final height = (mark.y2 - mark.y1).abs() * mmToPt;
    final horizontal = width >= height;
    return pw.Positioned(
      left: left,
      top: top,
      child: pw.Container(
        width: horizontal ? width : 0.4,
        height: horizontal ? 0.4 : height,
        color: PdfColors.black,
      ),
    );
  }

  static pw.TextAlign _align(String align) {
    switch (align) {
      case 'right':
        return pw.TextAlign.right;
      case 'left':
        return pw.TextAlign.left;
      default:
        return pw.TextAlign.center;
    }
  }

  static PdfColor _pdf(Color color) => PdfColor(color.r, color.g, color.b);

  static String _hex(Color color) {
    String channel(double value) =>
        (value * 255).round().clamp(0, 255).toRadixString(16).padLeft(2, '0');
    return '#${channel(color.r)}${channel(color.g)}${channel(color.b)}';
  }
}

class _PdfFonts {
  final pw.Font kufi;
  final pw.Font kufiBold;
  final pw.Font naskh;
  final pw.Font naskhBold;
  final pw.Font sans;
  final pw.Font sansBold;
  _PdfFonts({
    required this.kufi,
    required this.kufiBold,
    required this.naskh,
    required this.naskhBold,
    required this.sans,
    required this.sansBold,
  });

  pw.Font pick(String name, {bool bold = false}) {
    switch (name) {
      case 'Kufi':
        return bold ? kufiBold : kufi;
      case 'Sans':
        return bold ? sansBold : sans;
      default:
        return bold ? naskhBold : naskh;
    }
  }

  static Future<_PdfFonts> load() async {
    Future<pw.Font> read(String path) async =>
        pw.Font.ttf(await rootBundle.load(path));
    return _PdfFonts(
      kufi: await read('assets/fonts/NotoKufiArabic-Regular.ttf'),
      kufiBold: await read('assets/fonts/NotoKufiArabic-Bold.ttf'),
      naskh: await read('assets/fonts/NotoNaskhArabic-Regular.ttf'),
      naskhBold: await read('assets/fonts/NotoNaskhArabic-Bold.ttf'),
      sans: await read('assets/fonts/IBMPlexSansArabic-Regular.ttf'),
      sansBold: await read('assets/fonts/IBMPlexSansArabic-Bold.ttf'),
    );
  }
}
