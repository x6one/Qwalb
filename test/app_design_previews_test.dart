import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qawalib/data/catalog.dart';
import 'package:qawalib/model/project.dart';
import 'package:qawalib/screens/editor_screen.dart';
import 'package:qawalib/screens/export_screen.dart';
import 'package:qawalib/screens/library_page.dart';
import 'package:qawalib/screens/onboarding_screen.dart';
import 'package:qawalib/screens/opening_screen.dart';
import 'package:qawalib/screens/projects_page.dart';
import 'package:qawalib/screens/settings_screen.dart';
import 'package:qawalib/screens/template_detail_screen.dart';
import 'package:qawalib/storage/store.dart';
import 'package:qawalib/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app design previews', (tester) async {
    const names = [
      'splash',
      'onboarding',
      'library',
      'favorites',
      'projects',
      'projects-filled',
      'settings',
      'detail',
      'editor',
      'editor-names',
      'editor-review',
      'export-success',
    ];
    final dir = Directory('docs/previews/app-design');
    final update = Platform.environment['UPDATE_APP_PREVIEWS'] == '1';
    if (update) {
      final folder = Directory.systemTemp.createTempSync('qawalib-shots-');
      store = ProjectStore(overrideDirectory: folder);
      await _loadFonts();
      await tester.pump();
      final templates = (await tester.runAsync(loadCatalog))!;
      final sample = templates.firstWhere(
        (item) => item.id == 'official-frame',
      );
      final project = Project.create(sample)..heading = 'شهادة ليلى';
      dir.createSync(recursive: true);
      for (final brightness in [Brightness.light, Brightness.dark]) {
        final prefix = brightness.name;
        Future<void> shot(
          String name,
          Widget home, {
          bool settle = true,
        }) async {
          await _show(tester, home, brightness);
          if (settle) await tester.pump(const Duration(milliseconds: 700));
          await _capture(tester, '${dir.path}/$prefix-$name.png');
        }

        await shot('splash', const OpeningScreen(), settle: false);
        await shot('onboarding', OnboardingScreen(onDone: () async {}));
        await shot(
          'library',
          LibraryPage(
            templates: templates,
            favorites: {sample.id},
            favoritesOnly: false,
            loading: false,
            heroPrefix: 'shot-lib',
            onRefresh: () async {},
            onOpen: (_) {},
            onFavorite: (_) {},
          ),
        );
        await shot(
          'favorites',
          LibraryPage(
            templates: templates,
            favorites: {},
            favoritesOnly: true,
            loading: false,
            heroPrefix: 'shot-fav',
            onRefresh: () async {},
            onOpen: (_) {},
            onFavorite: (_) {},
          ),
        );
        await shot(
          'projects',
          ProjectsPage(
            projects: const [],
            loading: false,
            onRefresh: () async {},
            onBrowse: () {},
          ),
        );
        await shot(
          'projects-filled',
          ProjectsPage(
            projects: [project],
            loading: false,
            onRefresh: () async {},
            onBrowse: () {},
          ),
        );
        await shot('settings', const SettingsScreen());
        await shot(
          'detail',
          TemplateDetailScreen(
            template: sample,
            heroTag: 'shot-detail-$prefix',
            favorite: true,
            onFavorite: () {},
          ),
        );
        await shot(
          'editor',
          EditorScreen(project: project, heroTag: 'shot-editor-$prefix'),
        );
        await tester.tap(find.text('الأسماء'));
        await tester.pump(const Duration(milliseconds: 300));
        await _capture(tester, '${dir.path}/$prefix-editor-names.png');
        await tester.tap(find.text('المراجعة'));
        await tester.pump(const Duration(milliseconds: 300));
        await _capture(tester, '${dir.path}/$prefix-editor-review.png');
        await shot(
          'export-success',
          ExportSuccess(onSave: () {}, onShare: () {}),
        );
      }
      folder.deleteSync(recursive: true);
    }
    for (final brightness in ['light', 'dark']) {
      for (final name in names) {
        final file = File('${dir.path}/$brightness-$name.png');
        expect(file.existsSync(), isTrue, reason: file.path);
        expect(file.lengthSync(), greaterThan(8000), reason: file.path);
      }
    }
  }, timeout: const Timeout(Duration(minutes: 3)));
}

Future<void> _show(
  WidgetTester tester,
  Widget home,
  Brightness brightness,
) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  await tester.pumpWidget(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      theme: buildQawalibTheme(Brightness.light),
      darkTheme: buildQawalibTheme(Brightness.dark),
      themeMode: brightness == Brightness.dark
          ? ThemeMode.dark
          : ThemeMode.light,
      home: Scaffold(body: home),
    ),
  );
  await tester.pump();
}

Future<void> _capture(WidgetTester tester, String path) async {
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byType(RepaintBoundary).first,
  );
  final image = await tester.runAsync(() => boundary.toImage(pixelRatio: 2));
  final bytes = await tester.runAsync(
    () => image!.toByteData(format: ui.ImageByteFormat.png),
  );
  File(path).writeAsBytesSync(bytes!.buffer.asUint8List());
}

Future<void> _loadFonts() async {
  Future<void> family(String name, List<String> files) async {
    final loader = FontLoader(name);
    for (final file in files) {
      loader.addFont(rootBundle.load(file));
    }
    await loader.load();
  }

  await family('Readex', [
    'assets/fonts/ReadexPro-Regular.ttf',
    'assets/fonts/ReadexPro-Medium.ttf',
    'assets/fonts/ReadexPro-SemiBold.ttf',
  ]);
  await family('Plex', [
    'assets/fonts/IBMPlexSansArabic-Regular.ttf',
    'assets/fonts/IBMPlexSansArabic-Medium.ttf',
    'assets/fonts/IBMPlexSansArabic-SemiBold.ttf',
    'assets/fonts/IBMPlexSansArabic-Bold.ttf',
  ]);
  await family('Kufi', [
    'assets/fonts/NotoKufiArabic-Regular.ttf',
    'assets/fonts/NotoKufiArabic-Bold.ttf',
  ]);
  await family('Naskh', [
    'assets/fonts/NotoNaskhArabic-Regular.ttf',
    'assets/fonts/NotoNaskhArabic-Bold.ttf',
  ]);
  final icons = _materialIconsFile();
  final loader = FontLoader('MaterialIcons');
  loader.addFont(
    Future<ByteData>.value(ByteData.sublistView(icons.readAsBytesSync())),
  );
  await loader.load();
}

File _materialIconsFile() {
  final roots = [
    Platform.environment['FLUTTER_ROOT'],
    '${Platform.environment['HOME']}/sdk/flutter',
  ].whereType<String>();
  for (final root in roots) {
    final file = File(
      '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    );
    if (file.existsSync()) return file;
  }
  throw StateError(
    'MaterialIcons-Regular.otf was not found. uses-material-design needs this font for captures.',
  );
}
