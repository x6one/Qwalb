import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qawalib/data/catalog.dart';
import 'package:qawalib/model/project.dart';
import 'package:qawalib/model/search.dart';
import 'package:qawalib/model/template.dart';
import 'package:qawalib/render/compose.dart';
import 'package:qawalib/render/ornaments.dart';
import 'package:qawalib/render/pdf_export.dart';
import 'package:qawalib/render/sheet.dart';
import 'package:qawalib/render/svg_path.dart';
import 'package:qawalib/storage/history.dart';
import 'package:qawalib/storage/store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Arabic search ignores diacritics, alef, and taa marbuta', () {
    expect(searchable('شَهادَة إتمام'), searchable('شهاده اتمام'));
  });

  test('SVG path parses a square and a curve', () {
    final square = parseSvgPath('M10 10 H90 V90 H10 Z');
    expect(square.first.op, 'M');
    expect(square.last.op, 'Z');
    expect(square.length, 5);
    final curve = parseSvgPath('M0 0 C10 0 10 10 0 10');
    expect(curve.last.op, 'C');
    expect(curve.last.n.length, 6);
  });

  test('Every ornament id resolves', () {
    expect(ornaments.length, greaterThanOrEqualTo(20));
    for (final spec in ornaments.values) {
      expect(spec.paths, isNotEmpty);
      for (final path in spec.paths) {
        expect(parseSvgPath(path), isNotEmpty);
      }
    }
  });

  test('Catalog templates are distinct layouts, including line art', () async {
    final templates = await loadCatalog();
    expect(templates.length, greaterThanOrEqualTo(40));
    expect(
      templates.map((template) => template.id).toSet().length,
      templates.length,
    );
    final signatures = templates
        .map((template) => template.structureSignature)
        .toSet();
    expect(signatures.length, templates.length);
    expect(
      templates.where((template) => template.category == 'تلوين').length,
      greaterThanOrEqualTo(6),
    );
    expect(
      templates.where((template) => template.lineArt).length,
      greaterThanOrEqualTo(6),
    );
    expect(
      templates.every((template) => template.license == 'CC0-1.0'),
      isTrue,
    );
    final plan = {
      'الشهادات',
      'بطاقات الأسماء',
      'الدعوات',
      'توزيعات',
      'جوازات الأنشطة',
      'تلوين',
      'مناسبات ثقافية',
    };
    expect(
      plan.every(
        (category) =>
            templates.any((template) => template.category == category),
      ),
      isTrue,
    );
  });

  test('Photos are stored as files, not base64 JSON', () async {
    final folder = Directory.systemTemp.createTempSync('qawalib-media-');
    final local = ProjectStore(overrideDirectory: folder);
    final template = (await loadCatalog()).first;
    final project = Project.create(template);
    project.entries = [
      Entry(
        name: 'نورة',
        photoBytes: Uint8List.fromList([1, 2, 3, 4]),
        photoDirty: true,
      ),
    ];
    project.outline = true;
    await local.save(project);
    final raw = File('${folder.path}/${project.id}.json').readAsStringSync();
    expect(raw.contains('photoBytes'), isFalse);
    expect(
      RegExp(r'"photo"\s*:\s*"[A-Za-z0-9+/=]{40,}"').hasMatch(raw),
      isFalse,
    );
    expect(raw.contains('media/'), isTrue);
    final restored = Project.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    expect(restored.outline, isTrue);
    expect(restored.entries.single.name, 'نورة');
    await local.hydrate(restored);
    expect(restored.entries.single.photoBytes, isNotNull);
    final thumb = File('${folder.path}/${restored.entries.single.thumbPath}');
    expect(thumb.existsSync(), isTrue);
    folder.deleteSync(recursive: true);
  });

  test('Text edits undo as one step', () {
    final history = EditHistory();
    final project = Project.create(Template.blank());
    final original = project.heading;
    history.textEdit(project);
    project.heading = 'نورة';
    history.textEdit(project);
    project.heading = 'نورة محمد';
    final restored = history.undo(project);
    expect(restored?.heading, original);
    final again = history.redo(restored!);
    expect(again?.heading, 'نورة محمد');
  });

  test('Long names are flagged before export', () async {
    final template = (await loadCatalog()).firstWhere(
      (item) => item.id == 'name-desk',
    );
    final project = Project.create(template);
    project.entries = [Entry(name: 'نورة محمد أحمد إبراهيم الخاطر الكواري')];
    final result = compose(
      template: template,
      project: project,
      pageIndex: 0,
      entry: project.entries.single,
    );
    expect(result.overflows.any((op) => op.role == 'name'), isTrue);
  });

  test('Crop marks sit outside small cards and inside a full page', () {
    final card = planSheet(90, 55);
    expect(card.cols, greaterThan(1));
    expect(card.externalMarks, isTrue);
    expect(card.place(0, mirror: false).marks, hasLength(8));
    final first = card.place(0, mirror: false).marks.first;
    expect(first.x1, lessThan(card.margin));

    final sheet = planSheet(297, 210);
    expect(sheet.cols, 1);
    expect(sheet.externalMarks, isFalse);
    expect(sheet.place(0, mirror: false).marks, hasLength(8));
  });

  test('Every bundled template exports in color and outline', () async {
    final templates = await loadCatalog();
    final out = Directory('build/template-proof')..createSync(recursive: true);
    for (final template in templates) {
      final project = Project.create(template);
      project.entries = [Entry(name: 'نورة محمد', detail: 'الصف الرابع')];
      for (final outline in [false, true]) {
        project.outline = outline;
        final bytes = await Documents.build(project);
        expect(
          ascii.decode(bytes.take(4).toList()),
          '%PDF',
          reason: template.id,
        );
        File(
          '${out.path}/${template.id}-${outline ? 'line' : 'color'}.pdf',
        ).writeAsBytesSync(bytes);
      }
    }
  });
}
