import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:qawalib/model/project.dart';
import 'package:qawalib/data/character_assets.dart';
import 'package:qawalib/model/template.dart';
import 'package:qawalib/theme/app_theme.dart';
import 'package:qawalib/theme/tokens.dart';
import 'package:qawalib/widgets/template_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('design previews exist for the phone', (tester) async {
    final dir = Directory('docs/previews');
    final update = Platform.environment['UPDATE_PREVIEWS'] == '1';
    if (update) {
      await _loadFonts();
      await tester.pump();
      final raw =
          jsonDecode(File('assets/templates/catalog.json').readAsStringSync())
              as Map<String, dynamic>;
      final templates = (raw['templates'] as List)
          .map((item) => Template.fromJson(item as Map<String, dynamic>))
          .toList();
      await tester.runAsync(() => loadCharacterAssets(templates));
      dir.createSync(recursive: true);
      final featured = templates.map((t) => t.id).toList();
      for (final id in featured) {
        final template = templates.firstWhere((item) => item.id == id);
        await _capture(
          tester,
          'docs/previews/$id.png',
          _SinglePreview(template: template),
          const Size(900, 760),
        );
        if (id.startsWith('character-')) {
          if (id == 'character-qatari-braids') {
            for (final lines in [false, true]) {
              await _capture(
                tester,
                'docs/previews/$id-photo-${lines ? 'line' : 'color'}.png',
                _SinglePreview(
                  template: template,
                  outline: lines,
                  withPhoto: true,
                ),
                const Size(900, 760),
              );
            }
          }
          await _capture(
            tester,
            'docs/previews/$id-outline.png',
            _SinglePreview(template: template, outline: true),
            const Size(900, 760),
          );
        }
      }
      await _capture(
        tester,
        'docs/previews/library-contact-sheet.png',
        _ContactSheet(templates: templates),
        const Size(980, 2900),
      );
    }
    final sheet = File('docs/previews/library-contact-sheet.png');
    expect(sheet.existsSync(), isTrue, reason: 'run with UPDATE_PREVIEWS=1');
    expect(sheet.lengthSync(), greaterThan(20000));
    for (final name in [
      'official-frame',
      'school-passport',
      'character-qatari-braids',
      'character-qatari-braids-outline',
    ]) {
      final file = File('docs/previews/$name.png');
      expect(file.existsSync(), isTrue);
      expect(file.lengthSync(), greaterThan(8000));
    }
  }, timeout: const Timeout(Duration(minutes: 3)));
}

Future<void> _loadFonts() async {
  Future<void> family(String name, List<String> files) async {
    final loader = FontLoader(name);
    for (final file in files) {
      loader.addFont(rootBundle.load(file));
    }
    await loader.load();
  }

  await family('Kufi', [
    'assets/fonts/NotoKufiArabic-Regular.ttf',
    'assets/fonts/NotoKufiArabic-Bold.ttf',
  ]);
  await family('Naskh', [
    'assets/fonts/NotoNaskhArabic-Regular.ttf',
    'assets/fonts/NotoNaskhArabic-Bold.ttf',
  ]);
  await family('Plex', [
    'assets/fonts/IBMPlexSansArabic-Regular.ttf',
    'assets/fonts/IBMPlexSansArabic-Bold.ttf',
  ]);
  await family('Readex', [
    'assets/fonts/ReadexPro-Regular.ttf',
    'assets/fonts/ReadexPro-Medium.ttf',
    'assets/fonts/ReadexPro-SemiBold.ttf',
  ]);
}

Future<void> _capture(
  WidgetTester tester,
  String path,
  Widget child,
  Size size,
) async {
  await tester.binding.setSurfaceSize(size);
  await tester.pumpWidget(
    MediaQuery(
      data: MediaQueryData(size: size),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildQawalibTheme(Brightness.light),
          home: Scaffold(
            backgroundColor: QawalibColors.ivory,
            body: RepaintBoundary(child: child),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 100)),
  );
  await tester.pump();
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byType(RepaintBoundary).first,
  );
  final image = await tester.runAsync(
    () => boundary.toImage(pixelRatio: size.height > 2000 ? 1 : 2),
  );
  final bytes = await tester.runAsync(
    () => image!.toByteData(format: ui.ImageByteFormat.png),
  );
  File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
  await tester.binding.setSurfaceSize(null);
}

class _ContactSheet extends StatelessWidget {
  final List<Template> templates;
  const _ContactSheet({required this.templates});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'قوالب · مكتبة البداية',
            style: TextStyle(
              fontFamily: QawalibType.display,
              fontWeight: FontWeight.w700,
              fontSize: 28,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 16,
            children: [
              for (final template in templates)
                SizedBox(
                  width: 176,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        height: 150,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: QawalibColors.lilac,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: TemplateView(template: template, sample: true),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        template.title,
                        style: const TextStyle(
                          fontFamily: QawalibType.display,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        '${template.category} · ${template.sizeLabel}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: QawalibColors.inkSoft,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SinglePreview extends StatelessWidget {
  final Template template;
  final bool outline;
  final bool withPhoto;
  const _SinglePreview({
    required this.template,
    this.outline = false,
    this.withPhoto = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            template.title,
            style: const TextStyle(
              fontFamily: QawalibType.display,
              fontWeight: FontWeight.w700,
              fontSize: 28,
            ),
          ),
          Text('${template.category} · ${template.sizeLabel}'),
          const SizedBox(height: 16),
          Expanded(
            child: ColoredBox(
              color: QawalibColors.lilac,
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: TemplateView(
                  template: template,
                  sample: true,
                  entry: withPhoto
                      ? Entry(
                          name: "صورة تجريبية مولّدة",
                          photoBytes: preparedFixture(),
                          faceOutline: outline,
                        )
                      : null,
                  project: outline
                      ? (Project.create(template)..outline = true)
                      : null,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

Uint8List preparedFixture() {
  final native = Platform.environment['QAWALIB_PREPARED_FACE'];
  if (native != null) return File(native).readAsBytesSync();

  final image = img.decodePng(
    File('test/fixtures/generated-child.png').readAsBytesSync(),
  )!;
  return Uint8List.fromList(
    img.encodePng(img.copyCrop(image, x: 340, y: 330, width: 640, height: 640)),
  );
}
