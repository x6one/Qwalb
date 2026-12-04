import 'package:flutter_test/flutter_test.dart';
import 'package:qawalib/data/catalog.dart';
import 'package:qawalib/model/project.dart';
import 'package:qawalib/render/compose.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'Twelve registered color/line pairs keep identical face geometry',
    () async {
      final templates = await loadCatalog();
      for (final t in templates.where((t) => t.id.startsWith('character-'))) {
        final color = compose(
          template: t,
          project: Project.create(t),
          pageIndex: 0,
        );
        final p = Project.create(t)..outline = true;
        final line = compose(template: t, project: p, pageIndex: 0);
        final a = color.ops.singleWhere((o) => o.role == 'face');
        final b = line.ops.singleWhere((o) => o.role == 'face');
        expect([a.x, a.y, a.w, a.h], [b.x, b.y, b.w, b.h]);
        expect(
          color.ops.singleWhere((o) => o.role == 'character').bytes,
          isNotEmpty,
        );
        expect(
          line.ops.singleWhere((o) => o.role == 'character').bytes,
          isNotEmpty,
        );
      }
    },
  );
}
