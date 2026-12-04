import 'dart:ui';

import 'units.dart';

class CropMark {
  final double x1;
  final double y1;
  final double x2;
  final double y2;
  const CropMark(this.x1, this.y1, this.x2, this.y2);
}

class TilePlacement {
  final double x;
  final double y;
  final List<CropMark> marks;
  const TilePlacement(this.x, this.y, this.marks);
}

class Imposition {
  final double pageWidth;
  final double pageHeight;
  final double tileWidth;
  final double tileHeight;
  final double margin;
  final double gap;
  final int cols;
  final int rows;
  final bool externalMarks;

  const Imposition({
    required this.pageWidth,
    required this.pageHeight,
    required this.tileWidth,
    required this.tileHeight,
    required this.margin,
    required this.gap,
    required this.cols,
    required this.rows,
    required this.externalMarks,
  });

  int get perPage => cols * rows;

  TilePlacement place(int index, {required bool mirror}) {
    final col = index % cols;
    final row = index ~/ cols;
    final usedCol = mirror ? cols - 1 - col : col;
    final x = margin + usedCol * (tileWidth + gap);
    final y = margin + row * (tileHeight + gap);
    return TilePlacement(x, y, marksFor(x, y));
  }

  List<CropMark> marksFor(double x, double y) {
    const length = 4.0;
    const inset = 3.0;
    if (externalMarks) {
      const offset = 1.2;
      return [
        CropMark(x - offset - length, y, x - offset, y),
        CropMark(x, y - offset - length, x, y - offset),
        CropMark(x + tileWidth + offset, y, x + tileWidth + offset + length, y),
        CropMark(x + tileWidth, y - offset - length, x + tileWidth, y - offset),
        CropMark(x - offset - length, y + tileHeight, x - offset, y + tileHeight),
        CropMark(x, y + tileHeight + offset, x, y + tileHeight + offset + length),
        CropMark(
          x + tileWidth + offset,
          y + tileHeight,
          x + tileWidth + offset + length,
          y + tileHeight,
        ),
        CropMark(
          x + tileWidth,
          y + tileHeight + offset,
          x + tileWidth,
          y + tileHeight + offset + length,
        ),
      ];
    }
    return [
      CropMark(x + inset, y + inset, x + inset + length, y + inset),
      CropMark(x + inset, y + inset, x + inset, y + inset + length),
      CropMark(x + tileWidth - inset - length, y + inset, x + tileWidth - inset, y + inset),
      CropMark(x + tileWidth - inset, y + inset, x + tileWidth - inset, y + inset + length),
      CropMark(x + inset, y + tileHeight - inset, x + inset + length, y + tileHeight - inset),
      CropMark(x + inset, y + tileHeight - inset - length, x + inset, y + tileHeight - inset),
      CropMark(
        x + tileWidth - inset - length,
        y + tileHeight - inset,
        x + tileWidth - inset,
        y + tileHeight - inset,
      ),
      CropMark(
        x + tileWidth - inset,
        y + tileHeight - inset - length,
        x + tileWidth - inset,
        y + tileHeight - inset,
      ),
    ];
  }
}

Imposition planSheet(double tileWidth, double tileHeight) {
  final landscape = tileWidth > tileHeight && tileWidth > 180;
  final pageWidth = landscape ? 297.0 : 210.0;
  final pageHeight = landscape ? 210.0 : 297.0;
  const preferredGap = 8.0;
  const preferredMargin = 8.0;
  var cols = ((pageWidth - 2 * preferredMargin + preferredGap) / (tileWidth + preferredGap))
      .floor();
  var rows = ((pageHeight - 2 * preferredMargin + preferredGap) / (tileHeight + preferredGap))
      .floor();
  if (cols < 1) cols = 1;
  if (rows < 1) rows = 1;
  final neededW = cols * tileWidth + (cols - 1) * preferredGap;
  final neededH = rows * tileHeight + (rows - 1) * preferredGap;
  var marginX = ((pageWidth - neededW) / 2).clamp(0.0, 30.0);
  var marginY = ((pageHeight - neededH) / 2).clamp(0.0, 30.0);
  if (neededW > pageWidth) {
    cols = 1;
    marginX = 0;
  }
  if (neededH > pageHeight) {
    rows = 1;
    marginY = 0;
  }
  final gap = preferredGap;
  final external = marginX >= 6 && marginY >= 6 && gap >= 6 && cols * rows > 0 &&
      (pageWidth - cols * tileWidth) >= 6;
  return Imposition(
    pageWidth: pageWidth,
    pageHeight: pageHeight,
    tileWidth: tileWidth,
    tileHeight: tileHeight,
    margin: marginX < marginY ? marginX : marginY,
    gap: gap,
    cols: cols,
    rows: rows,
    externalMarks: external && marginX >= 6 && marginY >= 6,
  );
}

/// Used by the live sheet preview. Marks are in millimetres.
List<Offset> markPoints(CropMark mark) => [
  Offset(mark.x1, mark.y1),
  Offset(mark.x2, mark.y2),
];

double pt(double millimeters) => millimeters * mmToPt;
