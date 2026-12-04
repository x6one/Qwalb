import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qawalib/main.dart';
import 'package:qawalib/storage/store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Library opens and a name reaches review', (tester) async {
    final folder = Directory.systemTemp.createTempSync('qawalib-test-');
    store = ProjectStore(overrideDirectory: folder);
    tester.view.physicalSize = const Size(420, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(() {
      if (folder.existsSync()) folder.deleteSync(recursive: true);
    });

    await tester.pumpWidget(const QawalibApp());
    await tester.pump();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pump(const Duration(seconds: 2));

    for (var i = 0; i < 20 && find.text('ابدأ').evaluate().isEmpty; i++) {
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 30));
      });
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('تخطّي'), findsOneWidget);
    await tester.tap(find.text('تخطّي'));
    await tester.pump();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 400));
    });
    await tester.pumpAndSettle();

    for (
      var i = 0;
      i < 30 && find.text('إطار الصورة الرسمي').evaluate().isEmpty;
      i++
    ) {
      await tester.runAsync(() async {
        await Future<void>.delayed(const Duration(milliseconds: 30));
      });
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.text('المكتبة'), findsWidgets);
    await tester.enterText(find.byType(TextField), 'إطار');
    await tester.pumpAndSettle();
    expect(find.text('إطار الصورة الرسمي'), findsWidgets);
    await tester.tap(find.text('إطار الصورة الرسمي').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('استخدم القالب'));
    await tester.pump();
    await tester.runAsync(() async {
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();
    expect(find.text('تعديل القالب'), findsOneWidget);
    await tester.tap(find.text('متابعة'));
    await tester.pumpAndSettle();
    expect(find.text('لصق الأسماء'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'نورة محمد');
    await tester.tap(find.text('متابعة'));
    await tester.pumpAndSettle();
    expect(find.text('نورة محمد'), findsWidgets);
  });
}
