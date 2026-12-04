import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qawalib/screens/opening_screen.dart';
import 'package:qawalib/storage/store.dart';

void main() {
  testWidgets('Reduce Motion skips the opening wordmark overlay', (
    tester,
  ) async {
    final folder = Directory.systemTemp.createTempSync('qawalib-motion-');
    store = ProjectStore(overrideDirectory: folder);
    await tester.pumpWidget(
      MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(disableAnimations: true),
          child: child!,
        ),
        home: const OpeningScreen(),
      ),
    );
    await tester.pump();
    expect(
      find.byWidgetPredicate((w) => w is Text && w.style?.fontSize == 64),
      findsNothing,
    );
    await tester.pumpWidget(const SizedBox());
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
  });
}
