import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'model.dart';

class Documents {
  static pw.Widget position({
    double? left,
    double? right,
    double? top,
    double? bottom,
    double? width,
    double? height,
    required pw.Widget child,
  }) => pw.Positioned(
    left: left,
    right: right,
    top: top,
    bottom: bottom,
    child: pw.SizedBox(width: width, height: height, child: child),
  );

  static pw.Widget illustration(bool coloring, int style, int color) {
    final fill = coloring
        ? 'white'
        : '#${(color & 0xffffff).toRadixString(16).padLeft(6, '0')}';
    final stroke = coloring ? 'black' : fill;
    final shapes = [
      '<circle cx="45" cy="45" r="22"/><circle cx="85" cy="45" r="22"/><circle cx="45" cy="85" r="22"/><circle cx="85" cy="85" r="22"/><circle cx="65" cy="65" r="22"/>',
      '<path d="M65 15 L79 45 L113 49 L88 73 L94 108 L65 92 L35 108 L41 73 L17 49 L51 45 Z"/>',
      '<path d="M20 20 H110 V90 H20 Z M65 20 V90 M25 100 H105"/><path d="M35 38 H54 M76 38 H96 M35 55 H54 M76 55 H96"/>',
      '<circle cx="65" cy="55" r="35"/><path d="M43 87 L35 120 L65 105 L95 120 L87 87"/>',
      '<path d="M20 50 Q10 10 45 20 Q65 0 85 20 Q120 10 110 50 L102 115 H28 Z M25 65 H105 M65 50 V115"/>',
    ];
    return pw.SvgImage(
      svg:
          '<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 130 130"><g fill="$fill" stroke="$stroke" stroke-width="3" stroke-linejoin="round">${shapes[style % shapes.length]}</g></svg>',
    );
  }

  static Future<Uint8List> build(Project project) async {
    final font = pw.Font.ttf(await rootBundle.load('assets/fonts/Naskh.ttf'));
    final doc = pw.Document();
    final design = project.design;
    const unit = PdfPageFormat.mm;
    final w = design.width * unit, h = design.height * unit;
    final format = design.width > 210
        ? PdfPageFormat.a4.landscape
        : PdfPageFormat.a4;
    final full =
        w >= format.width - 20 * unit || h >= format.height - 20 * unit;
    final margin = full ? 0.0 : 10 * unit;
    final cols = ((format.width - 2 * margin + 4 * unit) / (w + 4 * unit))
        .floor()
        .clamp(1, 20);
    final rows = ((format.height - 2 * margin + 4 * unit) / (h + 4 * unit))
        .floor()
        .clamp(1, 30);
    final perPage = cols * rows;
    final entries = [
      for (final e in project.entries)
        for (var c = 0; c < project.copies; c++) e,
    ];
    for (var start = 0; start < entries.length; start += perPage) {
      final chunk = entries.skip(start).take(perPage).toList();
      for (var side = 0; side < (design.duplex ? 2 : 1); side++) {
        final back = side == 1;
        doc.addPage(
          pw.Page(
            pageFormat: format,
            margin: pw.EdgeInsets.zero,
            theme: pw.ThemeData.withFont(base: font, bold: font),
            build: (_) => pw.Stack(
              children: [
                for (var i = 0; i < chunk.length; i++)
                  position(
                    left:
                        margin +
                        (back ? cols - 1 - i % cols : i % cols) *
                            (w + 4 * unit),
                    top: margin + (i ~/ cols) * (h + 4 * unit),
                    width: w,
                    height: h,
                    child: tile(project, chunk[i], back),
                  ),
              ],
            ),
          ),
        );
      }
    }
    return doc.save();
  }

  static pw.Widget tile(Project p, Entry e, bool back) {
    final d = p.design;
    final c = p.coloring ? PdfColors.black : PdfColor.fromInt(p.color);
    final fill = p.coloring ? PdfColors.white : c;
    final w = d.width * PdfPageFormat.mm, h = d.height * PdfPageFormat.mm;
    pw.Widget text(String value, double size, {PdfColor? color}) =>
        pw.Directionality(
          textDirection: pw.TextDirection.rtl,
          child: pw.Text(
            value,
            textAlign: pw.TextAlign.center,
            style: pw.TextStyle(
              fontSize: size,
              color: color ?? PdfColors.black,
            ),
          ),
        );
    final scale = (d.width / 105).clamp(.6, 2.5);
    return pw.Container(
      decoration: pw.BoxDecoration(
        color: PdfColors.white,
        border: p.cropMarks
            ? pw.Border.all(color: PdfColors.grey400, width: .3)
            : null,
      ),
      child: pw.Stack(
        children: [
          if (p.background != null)
            pw.Positioned.fill(
              child: pw.Image(
                pw.MemoryImage(p.background!),
                fit: pw.BoxFit.cover,
              ),
            ),
          if (p.background == null) ...[
            if (d.category == 'الملصقات' ||
                d.category == 'التوزيعات' ||
                d.category == 'أوراق الأنشطة')
              position(
                left: w * .35,
                top: h * .22,
                width: w * .30,
                height: h * .26,
                child: illustration(p.coloring, d.style, p.color),
              ),

            if (d.style == 0)
              pw.Positioned.fill(
                child: pw.Container(
                  margin: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: c, width: 1.5),
                  ),
                ),
              ),
            if (d.style == 1)
              position(
                left: 0,
                right: 0,
                top: 0,
                height: h * .07,
                child: pw.Container(
                  decoration: pw.BoxDecoration(
                    color: fill,
                    border: p.coloring
                        ? pw.Border.all(color: PdfColors.black)
                        : null,
                  ),
                ),
              ),
            if (d.style == 2)
              position(
                left: 0,
                top: 0,
                bottom: 0,
                width: w * .08,
                child: pw.Container(
                  decoration: pw.BoxDecoration(
                    color: fill,
                    border: p.coloring
                        ? pw.Border.all(color: PdfColors.black)
                        : null,
                  ),
                ),
              ),
            if (d.style == 3)
              pw.Positioned.fill(
                child: pw.Container(
                  margin: const pw.EdgeInsets.all(7),
                  decoration: pw.BoxDecoration(
                    border: pw.Border.all(color: c, width: 4),
                    borderRadius: pw.BorderRadius.circular(16),
                  ),
                ),
              ),
            if (d.style == 4) ...[
              position(
                left: 0,
                right: 0,
                top: 0,
                height: h * .13,
                child: pw.Container(
                  decoration: pw.BoxDecoration(
                    color: fill,
                    border: p.coloring
                        ? pw.Border.all(color: PdfColors.black)
                        : null,
                  ),
                ),
              ),
              position(
                left: 0,
                right: 0,
                bottom: 0,
                height: h * .045,
                child: pw.Container(
                  decoration: pw.BoxDecoration(
                    color: fill,
                    border: p.coloring
                        ? pw.Border.all(color: PdfColors.black)
                        : null,
                  ),
                ),
              ),
            ],
          ],
          position(
            top: h * .09,
            left: w * .12,
            right: w * .12,
            child: text(
              back ? 'بيانات النشاط' : p.heading,
              15 * scale,
              color: d.style == 4 && !p.coloring ? PdfColors.white : c,
            ),
          ),
          if (d.photo && !back && e.photo != null)
            position(
              left: p.photoX * w,
              top: p.photoY * h,
              width: p.photoW * w,
              height: p.photoH * h,
              child: pw.ClipRect(
                child: pw.Container(
                  alignment: pw.Alignment(e.dx, e.dy),
                  child: pw.Transform.scale(
                    scale: e.zoom,
                    child: pw.Image(
                      pw.MemoryImage(e.photo!),
                      fit: pw.BoxFit.cover,
                      width: p.photoW * w,
                      height: p.photoH * h,
                    ),
                  ),
                ),
              ),
            ),
          position(
            top: h * p.nameY,
            left: w * .09,
            right: w * .09,
            child: text(
              p.blankNames ? '................................' : e.name,
              p.nameSize * scale,
            ),
          ),
          position(
            top: h * .70,
            left: w * .1,
            right: w * .1,
            child: text(
              back
                  ? 'التاريخ: ..................    النشاط: ..................'
                  : p.message,
              9 * scale,
            ),
          ),
          position(
            top: h * .82,
            left: w * .1,
            right: w * .1,
            child: text(e.detail, 10 * scale),
          ),
          position(
            top: h * .90,
            left: w * .1,
            right: w * .1,
            child: text(p.fixed, 9 * scale),
          ),
        ],
      ),
    );
  }
}
