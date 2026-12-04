import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qawalib/data/catalog.dart';
import 'package:qawalib/model/project.dart';
import 'package:qawalib/screens/export_screen.dart';
import 'package:qawalib/screens/onboarding_screen.dart';
import 'package:qawalib/screens/projects_page.dart';
import 'package:qawalib/screens/settings_screen.dart';
import 'package:qawalib/screens/template_detail_screen.dart';
import 'package:qawalib/screens/editor_screen.dart';
import 'package:qawalib/screens/library_page.dart';
import 'package:qawalib/storage/store.dart';
import 'package:qawalib/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('main screens fit SE, Pro Max, and larger text', (tester) async {
    final folder = Directory.systemTemp.createTempSync('qawalib-layout-');
    store = ProjectStore(overrideDirectory: folder);
    addTearDown(() {
      if (folder.existsSync()) folder.deleteSync(recursive: true);
    });
    final templates = (await tester.runAsync(loadCatalog))!;
    final sample = templates.first;
    final project = Project.create(sample)..heading = 'مشروع تجريبي';
    final sizes = [const Size(320, 568), const Size(430, 932)];
    final scales = [1.0, 1.4];

    Future<void> check(Widget home, Size size, double scale) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          theme: buildQawalibTheme(Brightness.light),
          darkTheme: buildQawalibTheme(Brightness.dark),
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(textScaler: TextScaler.linear(scale)),
            child: child!,
          ),
          home: Scaffold(body: home),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        tester.takeException(),
        isNull,
        reason: '${home.runtimeType} ${size.width}x$scale',
      );
    }

    final screens = <Widget>[
      LibraryPage(
        templates: templates,
        favorites: {sample.id},
        favoritesOnly: false,
        loading: false,
        heroPrefix: 'layout',
        onRefresh: () async {},
        onOpen: (_) {},
        onFavorite: (_) {},
      ),
      LibraryPage(
        templates: templates,
        favorites: {},
        favoritesOnly: true,
        loading: false,
        heroPrefix: 'layout-fav',
        onRefresh: () async {},
        onOpen: (_) {},
        onFavorite: (_) {},
      ),
      ProjectsPage(
        projects: [project],
        loading: false,
        onRefresh: () async {},
        onBrowse: () {},
      ),
      ProjectsPage(
        projects: const [],
        loading: false,
        onRefresh: () async {},
        onBrowse: () {},
      ),
      const SettingsScreen(),
      OnboardingScreen(onDone: () async {}),
      TemplateDetailScreen(
        template: sample,
        heroTag: 'layout-detail',
        favorite: false,
        onFavorite: () {},
      ),
      EditorScreen(project: project, heroTag: 'layout-editor'),
      ExportSuccess(onSave: () {}, onShare: () {}),
    ];

    for (final size in sizes) {
      for (final scale in scales) {
        for (final screen in screens) {
          await check(screen, size, scale);
        }
      }
    }
    await tester.pumpWidget(const SizedBox());
    addTearDown(tester.view.resetPhysicalSize);
  });
}
