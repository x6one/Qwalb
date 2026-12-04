import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qawalib/data/catalog.dart';
import 'package:qawalib/model/project.dart';
import 'package:qawalib/screens/editor_screen.dart';
import 'package:qawalib/screens/library_page.dart';
import 'package:qawalib/screens/projects_page.dart';
import 'package:qawalib/storage/store.dart';
import 'package:qawalib/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('focused editor fields stay fully above the keyboard', (
    tester,
  ) async {
    final folder = Directory.systemTemp.createTempSync('qawalib-keyboard-');
    store = ProjectStore(overrideDirectory: folder);
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.view.resetViewInsets();
      if (folder.existsSync()) folder.deleteSync(recursive: true);
    });
    final templates = (await tester.runAsync(loadCatalog))!;
    final sample = templates.firstWhere((item) => item.photo);
    final project = Project.create(sample)..heading = 'شهادة ليلى';

    for (final size in const [Size(320, 568), Size(430, 932)]) {
      await _pumpEditor(tester, project, size, keyboard: 0);
      const labels = ['عنوان القالب', 'اسم الجهة', 'النص الثابت'];
      for (var index = 0; index < labels.length; index++) {
        await _focusThenShowKeyboard(
          tester,
          find.byType(TextFormField, skipOffstage: false).at(index),
          size,
          300,
        );
        _expectFieldAboveKeyboard(tester, labels[index], size, 300);
        expect(
          find.text('متابعة'),
          findsNothing,
          reason: 'continue covers fields while typing',
        );
        await tester.tap(find.text('تعديل القالب'));
        await tester.pump();
        tester.view.viewInsets = FakeViewPadding.zero;
        await tester.pumpAndSettle();
      }

      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pumpAndSettle();
      await tester.tap(find.text('الأسماء'));
      await tester.pumpAndSettle();
      await _focusThenShowKeyboard(
        tester,
        find.ancestor(
          of: find.text('الاسم 1', skipOffstage: false),
          matching: find.byType(TextFormField, skipOffstage: false),
        ),
        size,
        300,
      );
      _expectFieldAboveKeyboard(tester, 'الاسم 1', size, 300);
      await tester.fling(
        find.byType(ListView).first,
        const Offset(0, 120),
        800,
      );
      await tester.pumpAndSettle();
      expect(_editing(), isFalse, reason: 'drag dismisses the keyboard');

      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pumpAndSettle();
      await tester.tap(find.text('لصق الأسماء'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(TextField).last);
      await tester.pump();
      await _openKeyboard(tester, size, 280);
      _expectFieldAboveKeyboard(tester, 'نورة محمد\nمريم جابر', size, 280);
      await tester.tapAt(const Offset(8, 8));
      await tester.pump();
      expect(_editing(), isFalse, reason: 'tap outside dismisses the keyboard');
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pumpAndSettle();
      if (find.text('تطبيق').evaluate().isNotEmpty) {
        await tester.tap(
          find.text('إلغاء').hitTestable().evaluate().isEmpty
              ? find.text('تطبيق')
              : find.text('إلغاء'),
        );
        await tester.pumpAndSettle();
      }
    }
  });

  testWidgets('search and rename stay visible above the keyboard', (
    tester,
  ) async {
    final folder = Directory.systemTemp.createTempSync(
      'qawalib-keyboard-search-',
    );
    store = ProjectStore(overrideDirectory: folder);
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() {
      debugDefaultTargetPlatformOverride = null;
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      tester.view.resetViewInsets();
      if (folder.existsSync()) folder.deleteSync(recursive: true);
    });
    final templates = (await tester.runAsync(loadCatalog))!;
    final sample = templates.first;
    final project = Project.create(sample)..heading = 'مشروع التجربة';

    for (final size in const [Size(320, 568), Size(430, 932)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          theme: buildQawalibTheme(Brightness.light),
          home: Scaffold(
            body: LibraryPage(
              templates: templates,
              favorites: const {},
              favoritesOnly: false,
              loading: false,
              heroPrefix: 'keys',
              onRefresh: () async {},
              onOpen: (_) {},
              onFavorite: (_) {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final search = find.byType(TextField);
      await tester.ensureVisible(search);
      await tester.tap(search);
      await tester.pump();
      await _openKeyboard(tester, size, 300);
      _expectFieldAboveKeyboard(
        tester,
        'ابحث عن شخصية، جواز، إطار…',
        size,
        300,
      );
      await tester.fling(
        find.byType(CustomScrollView),
        const Offset(0, 80),
        700,
      );
      await tester.pumpAndSettle();
      expect(_editing(), isFalse);

      tester.view.viewInsets = FakeViewPadding.zero;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          theme: buildQawalibTheme(Brightness.light),
          home: Scaffold(
            body: ProjectsPage(
              projects: [project],
              loading: false,
              onRefresh: () async {},
              onBrowse: () {},
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('إعادة تسمية'));
      await tester.pumpAndSettle();
      await _openKeyboard(tester, size, 300);
      await tester.pumpAndSettle();
      _expectFieldAboveKeyboard(tester, 'العنوان', size, 300);
      await tester.tap(find.text('إلغاء'));
      await tester.pumpAndSettle();
    }
  });
}

Future<void> _pumpEditor(
  WidgetTester tester,
  Project project,
  Size size, {
  required double keyboard,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
  await tester.pumpWidget(
    MaterialApp(
      locale: const Locale('ar'),
      theme: buildQawalibTheme(Brightness.light),
      home: EditorScreen(
        key: ValueKey(size),
        project: project,
        heroTag: 'keyboard-${size.width}',
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _openKeyboard(
  WidgetTester tester,
  Size size,
  double keyboard,
) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.view.viewInsets = FakeViewPadding(bottom: keyboard);
  await tester.pumpAndSettle();
}

Future<void> _focusThenShowKeyboard(
  WidgetTester tester,
  Finder field,
  Size size,
  double keyboard,
) async {
  tester.view.viewInsets = FakeViewPadding.zero;
  await tester.pumpAndSettle();
  if (field.evaluate().isEmpty) {
    final seen = tester
        .widgetList<Text>(find.byType(Text, skipOffstage: false))
        .map((widget) => widget.data)
        .toList();
    fail('missing field. saw $seen');
  }
  await tester.ensureVisible(field);
  await tester.pumpAndSettle();
  await tester.tap(field);
  await tester.pump();
  await _openKeyboard(tester, size, keyboard);
}

void _expectFieldAboveKeyboard(
  WidgetTester tester,
  String label,
  Size size,
  double keyboard,
) {
  final finder = find.ancestor(
    of: find.text(label, skipOffstage: false),
    matching: find.byType(InputDecorator, skipOffstage: false),
  );
  if (finder.evaluate().isEmpty) {
    final seen = tester
        .widgetList<Text>(find.byType(Text, skipOffstage: false))
        .map((widget) => widget.data)
        .toList();
    fail('missing "$label". saw $seen');
  }
  final rect = tester.getRect(finder.first);
  final keyboardTop = size.height - keyboard;
  expect(
    rect.top,
    greaterThanOrEqualTo(0),
    reason: '$label top on ${size.width.toInt()}x${size.height.toInt()}',
  );
  expect(
    rect.bottom,
    lessThanOrEqualTo(keyboardTop + 1),
    reason: '$label bottom on ${size.width.toInt()}x${size.height.toInt()}',
  );
  expect(rect.height, greaterThan(8));
}

bool _editing() {
  final focus = FocusManager.instance.primaryFocus;
  final widget = focus?.context?.widget;
  return widget is EditableText ||
      widget is TextField ||
      widget is TextFormField;
}
