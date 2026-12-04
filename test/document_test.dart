import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qawalib/document.dart';
import 'package:qawalib/model.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Arabic search ignores diacritics and alef forms', () {
    expect(searchable('شَهادَة إتمام'), searchable('شهادة اتمام'));
  });
  test('Coloring and imported content survive serialization', () {
    final design = Design.fromJson(
      jsonDecode(File('assets/templates/catalog.json').readAsStringSync())[0],
    );
    final project = Project.create(design)..coloring = true;
    project.entries = [
      Entry(name: 'نورة', photo: Uint8List.fromList([1, 2, 3])),
    ];
    final restored = project.clone();
    expect(restored.coloring, true);
    expect(restored.entries.single.name, 'نورة');
    expect(restored.entries.single.photo, [1, 2, 3]);
  });
  test('Every bundled template exports locally in both modes', () async {
    final catalog =
        jsonDecode(await rootBundle.loadString('assets/templates/catalog.json'))
            as List;
    expect(catalog.map((e) => e['id']).toSet().length, catalog.length);
    final out = Directory('build/template-proof')..createSync(recursive: true);
    for (final item in catalog) {
      final p = Project.create(Design.fromJson(item));
      p.entries = [Entry(name: 'نورة محمد', detail: 'الصف الرابع')];
      for (final coloring in [false, true]) {
        p.coloring = coloring;
        final bytes = await Documents.build(p);
        expect(
          ascii.decode(bytes.take(4).toList()),
          '%PDF',
          reason: p.design.id,
        );
        File(
          '${out.path}/${p.design.id}-${coloring ? 'line' : 'color'}.pdf',
        ).writeAsBytesSync(bytes);
      }
    }
  });
}
