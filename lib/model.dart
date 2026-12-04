// ignore_for_file: deprecated_member_use
// Keep compatibility with Flutter releases before Material UI's package split.
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

const categories = [
  'الكل',
  'بطاقات الأسماء',
  'الشهادات',
  'الملصقات',
  'التوزيعات',
  'الدعوات',
  'جوازات الأنشطة',
  'أوراق الأنشطة',
  'بطاقات المناسبات',
];
const ink = Color(0xff29263f);
const coral = Color(0xffffae95);
const paper = Color(0xfffaf8f6);

String searchable(String value) => value
    .replaceAll(RegExp(r'[\u064B-\u065F\u0670\u0640]'), '')
    .replaceAll(RegExp('[أإآ]'), 'ا')
    .replaceAll('ى', 'ي')
    .toLowerCase();

class Design {
  final String id, title, category, occasion;
  final double width, height;
  final int style, color;
  final bool photo, duplex;
  const Design({
    required this.id,
    required this.title,
    required this.category,
    required this.occasion,
    required this.width,
    required this.height,
    required this.style,
    required this.color,
    this.photo = false,
    this.duplex = false,
  });
  factory Design.fromJson(Map<String, dynamic> j) => Design(
    id: j['id'],
    title: j['title'],
    category: j['category'],
    occasion: j['occasion'],
    width: (j['width'] as num).toDouble(),
    height: (j['height'] as num).toDouble(),
    style: j['style'],
    color: j['color'],
    photo: j['photo'] ?? false,
    duplex: j['duplex'] ?? false,
  );
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'category': category,
    'occasion': occasion,
    'width': width,
    'height': height,
    'style': style,
    'color': color,
    'photo': photo,
    'duplex': duplex,
  };
}

class Entry {
  String name, detail;
  Uint8List? photo;
  double zoom, dx, dy;
  Entry({
    this.name = '',
    this.detail = '',
    this.photo,
    this.zoom = 1,
    this.dx = 0,
    this.dy = 0,
  });
  Map<String, dynamic> toJson() => {
    'name': name,
    'detail': detail,
    'photo': photo == null ? null : base64Encode(photo!),
    'zoom': zoom,
    'dx': dx,
    'dy': dy,
  };
  factory Entry.fromJson(Map<String, dynamic> j) => Entry(
    name: j['name'],
    detail: j['detail'],
    photo: j['photo'] == null ? null : base64Decode(j['photo']),
    zoom: (j['zoom'] ?? 1).toDouble(),
    dx: (j['dx'] ?? 0).toDouble(),
    dy: (j['dy'] ?? 0).toDouble(),
  );
}

class Project {
  final String id;
  Design design;
  String heading, fixed, message;
  double nameSize, nameY, photoX, photoY, photoW, photoH;
  int color;
  bool blankNames, cropMarks, coloring;
  int copies;
  List<Entry> entries;
  Uint8List? background;
  Project({
    required this.id,
    required this.design,
    required this.heading,
    this.fixed = '',
    this.message = '',
    this.nameSize = 22,
    this.nameY = .54,
    this.photoX = .36,
    this.photoY = .17,
    this.photoW = .28,
    this.photoH = .30,
    this.blankNames = false,
    this.cropMarks = true,
    this.coloring = false,
    this.copies = 1,
    List<Entry>? entries,
    this.background,
    int? color,
  }) : entries = entries ?? [Entry()],
       color = color ?? design.color;
  factory Project.create(Design d) => Project(
    id: DateTime.now().microsecondsSinceEpoch.toString(),
    design: d,
    heading: d.title,
    message: d.category == 'الشهادات'
        ? 'تقديرًا للجهود المميزة والعطاء المستمر'
        : '',
  );
  Map<String, dynamic> toJson() => {
    'schema': 1,
    'id': id,
    'design': design.toJson(),
    'heading': heading,
    'fixed': fixed,
    'message': message,
    'nameSize': nameSize,
    'nameY': nameY,
    'photoX': photoX,
    'photoY': photoY,
    'photoW': photoW,
    'photoH': photoH,
    'coloring': coloring,
    'blankNames': blankNames,
    'cropMarks': cropMarks,
    'copies': copies,
    'entries': entries.map((e) => e.toJson()).toList(),
    'color': color,
    'background': background == null ? null : base64Encode(background!),
  };
  factory Project.fromJson(Map<String, dynamic> j) => Project(
    id: j['id'],
    design: Design.fromJson(j['design']),
    heading: j['heading'],
    fixed: j['fixed'] ?? '',
    message: j['message'] ?? '',
    nameSize: (j['nameSize'] ?? 22).toDouble(),
    nameY: (j['nameY'] ?? .54).toDouble(),
    photoX: (j['photoX'] ?? .36).toDouble(),
    photoY: (j['photoY'] ?? .17).toDouble(),
    photoW: (j['photoW'] ?? .28).toDouble(),
    photoH: (j['photoH'] ?? .3).toDouble(),
    coloring: j['coloring'] ?? false,
    blankNames: j['blankNames'] ?? false,
    cropMarks: j['cropMarks'] ?? true,
    copies: j['copies'] ?? 1,
    color: j['color'],
    entries: (j['entries'] as List).map((e) => Entry.fromJson(e)).toList(),
    background: j['background'] == null ? null : base64Decode(j['background']),
  );
  Project clone() => Project.fromJson(jsonDecode(jsonEncode(toJson())));
}
