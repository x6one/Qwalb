import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qawalib/data/catalog.dart';
import 'package:qawalib/model/project.dart';
import 'package:qawalib/services/face_photo.dart';
import 'package:qawalib/storage/store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final source = Uint8List.fromList([1, 2, 3]);
  final fitted = Uint8List.fromList([4, 5, 6]);
  test(
    'Each template passes its actual opening aspect to native alignment',
    () async {
      for (final template in await loadCatalog()) {
        final target = photoTarget(template);
        final layers = template.pages.expand((p) => p.layers);
        final opening = layers.firstWhere(
          (l) => l.type == (target.character ? 'face' : 'photo'),
        );
        expect(target.aspect, closeTo(opening.w / opening.h, 0.00001));
      }
    },
  );
  test(
    'Native bridge receives the opening instead of a generic square crop',
    () async {
      const channel = MethodChannel('qawalib/face');
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(channel, (call) async {
        final args = call.arguments as Map;
        expect(call.method, 'prepare');
        expect(args['aspect'], 0.8);
        expect(args['character'], false);
        expect(args['bytes'], source);
        return {
          'bytes': fitted,
          'detected': true,
          'aligned': true,
          'warning': '',
        };
      });
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      final result = await prepareFace(source, aspect: 0.8, character: false);
      expect(result.bytes, fitted);
      expect(result.aligned, true);
      expect(result.warning, isNull);
    },
  );
  test(
    'Replacement clears the previous photo transform and preserves the original',
    () async {
      final p = Project.create((await loadCatalog()).first);
      p.entries.first
        ..zoom = 2.6
        ..dx = 0.8
        ..dy = -0.5
        ..faceOutline = true;
      assignImportedPhotos(p, [
        (bytes: fitted, source: source, warning: null),
      ], replaceAt: 0);
      final entry = p.entries.single;
      expect([entry.zoom, entry.dx, entry.dy], [1, 0, 0]);
      expect(entry.automaticFaceFit, true);
      expect(entry.photoBytes, fitted);
      expect(entry.sourceBytes, source);
      expect(entry.faceOutline, true);
    },
  );
  test('Failed photo keeps its row so a batch cannot shift names', () async {
    final p = Project.create((await loadCatalog()).first)
      ..entries = [
        Entry(name: 'الأولى'),
        Entry(name: 'الثانية'),
        Entry(name: 'الثالثة'),
      ];
    assignImportedPhotos(p, [
      (bytes: fitted, source: source, warning: null),
      null,
      (bytes: source, source: source, warning: 'راجع المعاينة'),
    ]);
    expect(p.entries.map((e) => e.name), ['الأولى', 'الثانية', 'الثالثة']);
    expect(p.entries[1].photoBytes, isNull);
    expect(p.entries[1].fitWarning, isNotNull);
    expect(p.entries[2].photoBytes, source);
  });
  test(
    'Source and fit metadata survive saving, reopening and duplication',
    () async {
      final folder = Directory.systemTemp.createTempSync('qawalib-auto-');
      addTearDown(() => folder.deleteSync(recursive: true));
      final store = ProjectStore(overrideDirectory: folder);
      final p = Project.create((await loadCatalog()).first);
      assignImportedPhotos(p, [
        (bytes: fitted, source: source, warning: 'تنبيه'),
      ]);
      p.entries.single.faceOutline = true;
      await store.save(p);
      final restored = (await store.list()).single;
      await store.hydrate(restored);
      expect(restored.entries.single.sourceBytes, source);
      expect(restored.entries.single.automaticFaceFit, true);
      expect(restored.entries.single.fitWarning, 'تنبيه');
      final copy = await store.duplicate(restored);
      expect(copy.entries.single.sourceBytes, source);
      expect(copy.entries.single.faceOutline, true);
    },
  );
  test('Rapid batch entries have unique media identifiers', () {
    expect(List.generate(1000, (_) => Entry().id).toSet().length, 1000);
  });
}
