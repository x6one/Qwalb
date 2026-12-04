import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:qawalib/data/catalog.dart';
import 'package:qawalib/model/project.dart';
import 'package:qawalib/render/compose.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Generated portrait stays under the registered face opening in both modes',
    () async {
      final templates = await loadCatalog();
      final fixture = File(
        'test/fixtures/generated-child.png',
      ).readAsBytesSync();
      final meta =
          jsonDecode(File('assets/characters/index.json').readAsStringSync())
              as List;
      for (final data in meta) {
        final t = templates.singleWhere(
          (t) => t.id == "character-${data['id']}",
        );
        for (final outline in [false, true]) {
          final p = Project.create(t)..outline = outline;
          final e = Entry(photoBytes: fixture, faceOutline: outline);
          final ops = compose(
            template: t,
            project: p,
            pageIndex: 0,
            entry: e,
          ).ops;
          final face = ops.singleWhere((o) => o.role == 'face');
          final art = ops.singleWhere((o) => o.role == 'character');
          expect(ops.indexOf(face), lessThan(ops.indexOf(art)));
          expect(face.bytes, isNotEmpty);
          expect(face.dx, 0);
          expect(face.dy, 0);
          final bounds = data['faceBoundsNormalized'] as List;
          expect(face.x, closeTo(art.x + bounds[0] * art.w, .001));
          expect(face.y, closeTo(art.y + bounds[1] * art.h, .001));
          final overlay = img.decodePng(art.bytes!)!;
          final cx = ((bounds[0] + bounds[2] / 2) * overlay.width).round();
          final cy = ((bounds[1] + bounds[3] / 2) * overlay.height).round();
          expect(overlay.getPixel(cx, cy).a, 0, reason: t.id);
        }
      }
    },
  );
}
