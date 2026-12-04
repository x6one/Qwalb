import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:qawalib/data/catalog.dart';
import 'package:qawalib/model/project.dart';
import 'package:qawalib/model/search.dart';
import 'package:qawalib/render/compose.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('catalog sections are the seven groups, in order', () async {
    final templates = await loadCatalog();
    expect(catalogCategories, [
      'الكل',
      'الشهادات',
      'بطاقات الأسماء',
      'الدعوات',
      'توزيعات',
      'جوازات الأنشطة',
      'تلوين',
      'مناسبات ثقافية',
    ]);
    expect(
      templates.map((item) => item.category).toSet(),
      catalogCategories.skip(1).toSet(),
    );
    final manifest = File('licenses/manifest.json').readAsStringSync();
    for (final id in ['character-thobe', 'character-grad', 'character-eid']) {
      expect(manifest.contains(id), isTrue, reason: id);
      expect(templates.any((item) => item.id == id), isTrue, reason: id);
    }
  });

  test(
    'character templates share one renderer for color, outline, and the face hole',
    () async {
      final templates = await loadCatalog();
      final characters = templates.where(
        (item) => item.id.startsWith('character-'),
      );
      expect(characters.length, 3);
      for (final template in characters) {
        final color = compose(
          template: template,
          project: null,
          pageIndex: 0,
          sample: true,
        );
        final outlineProject = Project.create(template)..outline = true;
        final outline = compose(
          template: template,
          project: outlineProject,
          pageIndex: 0,
          sample: true,
        );
        expect(
          color.ops.any((op) => op.kind == 'path' && op.fill != null),
          isTrue,
          reason: template.id,
        );
        expect(
          outline.ops
              .where((op) => op.kind == 'path')
              .every((op) => op.fill == null),
          isTrue,
          reason: template.id,
        );
        expect(
          outline.ops.any(
            (op) =>
                op.role == 'face' && op.kind == 'ellipse' && op.fill == null,
          ),
          isTrue,
        );
        final withPhoto = Project.create(template)
          ..entries.first.photoBytes = Uint8List.fromList(
            List<int>.generate(64, (index) => index),
          );
        final faced = compose(
          template: template,
          project: withPhoto,
          pageIndex: 0,
          entry: withPhoto.entries.first,
        );
        final face = faced.ops.singleWhere((op) => op.role == 'face');
        expect(face.kind, 'image');
        expect(face.radius, greaterThan(10));
      }
    },
  );
}
