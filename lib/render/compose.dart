import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../model/project.dart';
import '../data/character_assets.dart';
import '../services/face_photo.dart';
import '../model/template.dart';
import '../theme/tokens.dart';
import 'ornaments.dart';
import 'units.dart';

class DrawOp {
  final String kind;
  final double x;
  final double y;
  final double w;
  final double h;
  final double x2;
  final double y2;
  final double radius;
  final Color? fill;
  final Color? stroke;
  final double strokeWidth;
  final String? ornament;
  final String text;
  final String font;
  final double size;
  final String align;
  final int maxLines;
  final bool overflow;
  final String role;
  final String? pathData;
  final Uint8List? bytes;
  final double zoom;
  final double dx;
  final double dy;

  const DrawOp({
    required this.kind,
    this.x = 0,
    this.y = 0,
    this.w = 0,
    this.h = 0,
    this.x2 = 0,
    this.y2 = 0,
    this.radius = 0,
    this.fill,
    this.stroke,
    this.strokeWidth = 0.4,
    this.ornament,
    this.text = '',
    this.font = 'Naskh',
    this.size = 12,
    this.align = 'center',
    this.maxLines = 2,
    this.overflow = false,
    this.role = '',
    this.pathData,
    this.bytes,
    this.zoom = 1,
    this.dx = 0,
    this.dy = 0,
  });
}

class ComposeResult {
  final List<DrawOp> ops;
  final List<DrawOp> overflows;
  const ComposeResult(this.ops, this.overflows);
}

const sampleCopy = {
  'name': 'ليلى أحمد',
  'detail': 'الصف الثالث',
  'fixed': 'مدرسة النور',
  'message': 'مع خالص التقدير',
};

ComposeResult compose({
  required Template template,
  required Project? project,
  required int pageIndex,
  Entry? entry,
  bool sample = false,
  bool placeholders = false,
}) {
  final page = template.pages[pageIndex.clamp(0, template.pages.length - 1)];
  final outline = project?.printsOutline ?? template.lineArt;
  final ops = <DrawOp>[];
  final overflows = <DrawOp>[];
  if (project?.backgroundBytes != null && pageIndex == 0) {
    ops.add(
      DrawOp(
        kind: 'image',
        x: 0,
        y: 0,
        w: template.width,
        h: template.height,
        bytes: project!.backgroundBytes,
      ),
    );
  }
  for (final layer in page.layers) {
    if (layer.role == 'paper' && project?.backgroundBytes != null) continue;
    switch (layer.type) {
      case 'rect':
      case 'ellipse':
      case 'line':
        ops.add(_shape(layer, outline));
      case 'ornament':
        ops.add(_ornament(layer, outline));
      case 'path':
        ops.add(_path(layer, outline));
      case 'character':
        final path = outline ? layer.ornament : layer.path;
        if (path != null && characterAssets[path] != null) {
          ops.add(
            DrawOp(
              kind: 'image',
              x: layer.x,
              y: layer.y,
              w: layer.w,
              h: layer.h,
              bytes: characterAssets[path],
              role: 'character',
            ),
          );
        }
      case 'face':
        ops.add(_face(layer, outline, entry));
      case 'text':
        final resolved = _resolveText(
          layer,
          template,
          project,
          entry,
          sample,
          placeholders,
        );
        final size = layer.role == 'name'
            ? layer.size * (project?.nameScale ?? 1)
            : layer.size;
        final overflow = resolved.isEmpty
            ? false
            : textOverflows(
                text: resolved,
                font: layer.font,
                sizePt: size,
                widthMm: layer.w,
                heightMm: layer.h,
                maxLines: layer.maxLines,
                align: layer.align,
              );
        final op = DrawOp(
          kind: 'text',
          x: layer.x,
          y: layer.y,
          w: layer.w,
          h: layer.h,
          text: resolved,
          font: layer.font,
          size: size,
          align: layer.align,
          maxLines: layer.maxLines,
          fill: _color(outline ? '#1A1A1A' : layer.color),
          overflow: overflow,
          role: layer.role ?? 'static',
        );
        ops.add(op);
        if (overflow) overflows.add(op);
      case 'photo':
        final bytes = entry?.photoBytes;
        if (bytes != null) {
          ops.add(
            DrawOp(
              kind: 'image',
              x: layer.x,
              y: layer.y,
              w: layer.w,
              h: layer.h,
              bytes: bytes,
              zoom: entry!.zoom,
              dx: entry.dx,
              dy: entry.dy,
              radius: 1.5,
            ),
          );
        } else {
          ops.add(
            DrawOp(
              kind: outline ? 'rect' : 'rect',
              x: layer.x,
              y: layer.y,
              w: layer.w,
              h: layer.h,
              radius: 1.5,
              fill: outline ? null : const Color(0xFFEBE8F3),
              stroke: outline ? const Color(0xFF1A1A1A) : QawalibColors.ink,
              strokeWidth: outline ? 0.55 : 0.3,
              role: 'photo',
            ),
          );
        }
    }
  }
  return ComposeResult(ops, overflows);
}

DrawOp _path(TemplateLayer layer, bool outline) {
  return DrawOp(
    kind: 'path',
    x: layer.x,
    y: layer.y,
    w: layer.w,
    h: layer.h,
    pathData: layer.path,
    fill: outline ? null : _color(layer.fill),
    stroke: outline ? const Color(0xFF1A1A1A) : _color(layer.stroke),
    strokeWidth: outline ? mathMax(layer.strokeWidth, 0.55) : layer.strokeWidth,
    role: layer.role ?? 'drawing',
  );
}

DrawOp _face(TemplateLayer layer, bool outline, Entry? entry) {
  final bytes = entry?.photoBytes;
  if (bytes != null) {
    return DrawOp(
      kind: 'image',
      x: layer.x,
      y: layer.y,
      w: layer.w,
      h: layer.h,
      bytes: entry!.faceOutline ? coloringFace(bytes) : bytes,
      zoom: entry.zoom,
      dx: entry.dx,
      dy: entry.dy,
      radius: 0,
      role: 'face',
    );
  }
  return DrawOp(
    kind: 'ellipse',
    x: layer.x,
    y: layer.y,
    w: layer.w,
    h: layer.h,
    fill: null,
    stroke: null,
    strokeWidth: 0,
    role: 'face',
  );
}

DrawOp _shape(TemplateLayer layer, bool outline) {
  final paper = layer.role == 'paper';
  final fill = paper
      ? const Color(0xFFFFFFFF)
      : (outline ? null : _color(layer.fill));
  final stroke = paper
      ? null
      : (outline ? const Color(0xFF1A1A1A) : _color(layer.stroke));
  return DrawOp(
    kind: layer.type,
    x: layer.x,
    y: layer.y,
    w: layer.w,
    h: layer.h,
    x2: layer.x2,
    y2: layer.y2,
    radius: layer.radius,
    fill: fill,
    stroke: stroke,
    strokeWidth: outline ? mathMax(layer.strokeWidth, 0.45) : layer.strokeWidth,
    role: layer.role ?? '',
  );
}

DrawOp _ornament(TemplateLayer layer, bool outline) {
  final spec = ornaments[layer.ornament ?? ''];
  final hasOpen =
      spec?.paths.any((path) => !path.contains('Z') && !path.contains('z')) ??
      false;
  final fill = outline ? null : _color(layer.fill);
  var stroke = outline ? const Color(0xFF1A1A1A) : _color(layer.stroke);
  if (stroke == null && hasOpen) stroke = fill ?? const Color(0xFF29263F);
  return DrawOp(
    kind: 'ornament',
    x: layer.x,
    y: layer.y,
    w: layer.w,
    h: layer.h,
    ornament: layer.ornament,
    fill: fill,
    stroke: stroke,
    strokeWidth: outline ? mathMax(layer.strokeWidth, 0.55) : layer.strokeWidth,
  );
}

String _resolveText(
  TemplateLayer layer,
  Template template,
  Project? project,
  Entry? entry,
  bool sample,
  bool placeholders,
) {
  final role = layer.role ?? 'static';
  switch (role) {
    case 'heading':
      final value = project?.heading ?? '';
      if (value.trim().isNotEmpty) return value;
      return layer.text.isNotEmpty ? layer.text : template.title;
    case 'name':
      if (project?.blankNames ?? false) return '················';
      final value = entry?.name ?? '';
      if (value.trim().isNotEmpty) return value;
      if (sample) return sampleCopy['name']!;
      if (placeholders) return 'الاسم';
      return '';
    case 'detail':
      final value = entry?.detail ?? '';
      if (value.trim().isNotEmpty) return value;
      if (sample) return sampleCopy['detail']!;
      if (placeholders) return 'التفاصيل';
      return '';
    case 'fixed':
      final value = project?.fixedText ?? '';
      if (value.trim().isNotEmpty) return value;
      if (sample) {
        return layer.text.isNotEmpty ? layer.text : sampleCopy['fixed']!;
      }
      return layer.text;
    case 'message':
      final value = project?.message ?? '';
      if (value.trim().isNotEmpty) return value;
      if (sample) {
        return layer.text.isNotEmpty ? layer.text : sampleCopy['message']!;
      }
      return layer.text;
    case 'handwritten':
      return layer.text;
    default:
      return layer.text;
  }
}

bool textOverflows({
  required String text,
  required String font,
  required double sizePt,
  required double widthMm,
  required double heightMm,
  required int maxLines,
  required String align,
}) {
  if (text.trim().isEmpty) return false;
  final painter = TextPainter(
    text: TextSpan(
      text: text,
      style: TextStyle(
        fontFamily: fontFamilyName(font),
        fontSize: sizePt,
        height: 1.2,
        fontWeight: font == 'Kufi' ? FontWeight.w700 : FontWeight.w400,
      ),
    ),
    textDirection: TextDirection.rtl,
    textAlign: textAlignOf(align),
    maxLines: maxLines,
  )..layout(maxWidth: widthMm * mmToPt);
  return painter.didExceedMaxLines || painter.height > heightMm * mmToPt + 0.8;
}

String fontFamilyName(String font) {
  switch (font) {
    case 'Kufi':
      return QawalibType.kufi;
    case 'Sans':
      return QawalibType.body;
    default:
      return QawalibType.naskh;
  }
}

TextAlign textAlignOf(String align) {
  switch (align) {
    case 'right':
      return TextAlign.right;
    case 'left':
      return TextAlign.left;
    default:
      return TextAlign.center;
  }
}

Color? _color(String? hex) {
  if (hex == null || hex.isEmpty || hex == 'none') return null;
  final cleaned = hex.replaceFirst('#', '');
  final value = int.parse(cleaned, radix: 16);
  return Color(0xFF000000 | value);
}

double mathMax(double a, double b) => a > b ? a : b;
double mathMin(double a, double b) => a < b ? a : b;
