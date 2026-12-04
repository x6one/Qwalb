import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qawalib/data/catalog.dart';
import 'package:qawalib/model/project.dart';
import 'package:qawalib/screens/editor_screen.dart';
import 'package:qawalib/screens/export_screen.dart';
import 'package:qawalib/screens/library_page.dart';
import 'package:qawalib/screens/onboarding_screen.dart';
import 'package:qawalib/screens/projects_page.dart';
import 'package:qawalib/screens/settings_screen.dart';
import 'package:qawalib/screens/template_detail_screen.dart';
import 'package:qawalib/storage/store.dart';
import 'package:qawalib/theme/app_theme.dart';
import 'package:qawalib/theme/tokens.dart';
import 'package:qawalib/widgets/template_view.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('theme text colors meet WCAG AA on both surfaces', () {
    for (final brightness in Brightness.values) {
      final theme = buildQawalibTheme(brightness);
      final scheme = theme.colorScheme;
      final styles = <String, TextStyle?>{
        'displaySmall': theme.textTheme.displaySmall,
        'headlineLarge': theme.textTheme.headlineLarge,
        'headlineMedium': theme.textTheme.headlineMedium,
        'titleLarge': theme.textTheme.titleLarge,
        'titleMedium': theme.textTheme.titleMedium,
        'titleSmall': theme.textTheme.titleSmall,
        'bodyLarge': theme.textTheme.bodyLarge,
        'bodyMedium': theme.textTheme.bodyMedium,
        'bodySmall': theme.textTheme.bodySmall,
        'labelLarge': theme.textTheme.labelLarge,
        'labelMedium': theme.textTheme.labelMedium,
      };
      final surfaces = <String, Color>{
        'surface': scheme.surface,
        'surfaceContainerHigh': scheme.surfaceContainerHigh,
        'surfaceContainer': scheme.surfaceContainer,
      };
      for (final styleEntry in styles.entries) {
        final style = styleEntry.value;
        expect(style?.color, isNotNull, reason: styleEntry.key);
        for (final surface in surfaces.entries) {
          final ratio = contrastRatio(style!.color!, surface.value);
          expect(
            ratio,
            greaterThanOrEqualTo(_minimum(style)),
            reason:
                '${brightness.name} ${styleEntry.key} on ${surface.key} = ${ratio.toStringAsFixed(2)}',
          );
        }
      }
      expect(
        contrastRatio(scheme.onPrimary, scheme.primary),
        greaterThanOrEqualTo(4.5),
      );
      expect(
        contrastRatio(QawalibColors.coral, QawalibColors.ink),
        greaterThanOrEqualTo(3),
      );
      expect(
        contrastRatio(QawalibColors.ivoryRaised, QawalibColors.ink),
        greaterThanOrEqualTo(4.5),
      );
    }
  });

  testWidgets('onboarding titles are ink on ivory and dark text on dark', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final brightness in Brightness.values) {
      final theme = buildQawalibTheme(brightness);
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          themeAnimationDuration: Duration.zero,
          home: OnboardingScreen(
            key: ValueKey(brightness),
            onDone: () async {},
          ),
        ),
      );
      await tester.pumpAndSettle();
      const titles = ['اختر قالبًا', 'أضف الأسماء والصور', 'احفظ PDF بالمقاس'];
      for (var i = 0; i < titles.length; i++) {
        if (i > 0) {
          await tester.tap(find.text('التالي'));
          await tester.pumpAndSettle();
        }
        final title = titles[i];
        final matches = find.text(title, skipOffstage: false);
        if (matches.evaluate().isEmpty) {
          final seen = tester
              .widgetList<Text>(find.byType(Text, skipOffstage: false))
              .map((widget) => widget.data)
              .toList();
          fail('missing "$title". saw $seen');
        }
        final text = tester.widget<Text>(matches.first);
        final color = text.style?.color ?? theme.colorScheme.onSurface;
        final ratio = contrastRatio(color, theme.colorScheme.surface);
        expect(color, theme.colorScheme.onSurface, reason: title);
        expect(
          ratio,
          greaterThanOrEqualTo(4.5),
          reason: '$title ${brightness.name} $ratio',
        );
      }
    }
  });

  testWidgets('visible text on every screen meets WCAG AA', (tester) async {
    final folder = Directory.systemTemp.createTempSync('qawalib-contrast-');
    store = ProjectStore(overrideDirectory: folder);
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
      if (folder.existsSync()) folder.deleteSync(recursive: true);
    });
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    final templates = (await tester.runAsync(loadCatalog))!;
    final sample = templates.first;
    final project = Project.create(sample)..heading = 'مشروع التجربة';
    final screens = <String, Widget>{
      'onboarding': OnboardingScreen(onDone: () async {}),
      'library': LibraryPage(
        templates: templates,
        favorites: {sample.id},
        favoritesOnly: false,
        loading: false,
        heroPrefix: 'contrast',
        onRefresh: () async {},
        onOpen: (_) {},
        onFavorite: (_) {},
      ),
      'projects': ProjectsPage(
        projects: [project],
        loading: false,
        onRefresh: () async {},
        onBrowse: () {},
      ),
      'settings': const SettingsScreen(),
      'detail': TemplateDetailScreen(
        template: sample,
        heroTag: 'contrast-detail',
        favorite: false,
        onFavorite: () {},
      ),
      'editor': EditorScreen(project: project, heroTag: 'contrast-editor'),
      'export': ExportSuccess(onSave: () {}, onShare: () {}),
    };

    for (final brightness in Brightness.values) {
      final theme = buildQawalibTheme(brightness);
      for (final screen in screens.entries) {
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('ar'),
            theme: theme,
            darkTheme: theme,
            themeMode: brightness == Brightness.dark
                ? ThemeMode.dark
                : ThemeMode.light,
            themeAnimationDuration: Duration.zero,
            home: Scaffold(body: screen.value),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        final failures = <String>[];
        final elements = find.byType(Text).evaluate();
        for (final element in elements) {
          final widget = element.widget as Text;
          final data = widget.data ?? widget.textSpan?.toPlainText() ?? '';
          if (data.trim().isEmpty || _insideTemplate(element)) continue;
          final style = widget.style ?? DefaultTextStyle.of(element).style;
          final color = style.color;
          if (color == null || color.a < 0.9) continue;
          final background =
              _backgroundOf(element) ?? theme.colorScheme.surface;
          final ratio = contrastRatio(color, background);
          final minimum = _minimum(style);
          final rescued = _controlContrast(element, color);
          if (ratio + 0.05 < minimum &&
              (rescued == null || rescued + 0.05 < minimum)) {
            failures.add(
              '"$data" ${ratio.toStringAsFixed(2)} < $minimum fg=${color.toARGB32().toRadixString(16)} bg=${background.toARGB32().toRadixString(16)}',
            );
          }
        }
        expect(
          failures,
          isEmpty,
          reason: '${brightness.name} ${screen.key}: ${failures.join('; ')}',
        );
      }
    }
  });
}

double? _controlContrast(Element element, Color color) {
  var segmented = false;
  element.visitAncestorElements((ancestor) {
    if (ancestor.widget is SegmentedButton) {
      segmented = true;
      return false;
    }
    return true;
  });
  if (!segmented) return null;
  final scheme = Theme.of(element).colorScheme;
  return math.max(
    contrastRatio(color, scheme.primary),
    contrastRatio(color, scheme.surface),
  );
}

bool _insideTemplate(Element element) {
  var inside = false;
  element.visitAncestorElements((ancestor) {
    final widget = ancestor.widget;
    if (widget is TemplateView || widget is TemplateImageLayer) {
      inside = true;
      return false;
    }
    return true;
  });
  return inside;
}

double contrastRatio(Color foreground, Color background) {
  final lighter = math.max(_luminance(foreground), _luminance(background));
  final darker = math.min(_luminance(foreground), _luminance(background));
  return (lighter + 0.05) / (darker + 0.05);
}

double _luminance(Color color) {
  double channel(double value) {
    return value <= 0.04045
        ? value / 12.92
        : math.pow((value + 0.055) / 1.055, 2.4).toDouble();
  }

  return 0.2126 * channel(color.r) +
      0.7152 * channel(color.g) +
      0.0722 * channel(color.b);
}

double _minimum(TextStyle style) {
  final size = style.fontSize ?? 14;
  final bold =
      (style.fontWeight ?? FontWeight.w400).value >= FontWeight.w700.value;
  final large = size >= 24 || (bold && size >= 18.66);
  return large ? 3 : 4.5;
}

Color? _backgroundOf(Element element) {
  Color? chipFill;
  element.visitAncestorElements((ancestor) {
    final widget = ancestor.widget;
    if (widget is ChoiceChip && widget.selected) {
      final theme = Theme.of(ancestor);
      chipFill = theme.chipTheme.selectedColor ?? theme.colorScheme.primary;
      return false;
    }
    final type = widget.runtimeType.toString();
    if (type == 'FilledButton' || type == 'ElevatedButton') {
      chipFill = Theme.of(ancestor).colorScheme.primary;
      return false;
    }
    if (type == 'TextButton' ||
        type == 'OutlinedButton' ||
        type == 'IconButton') {
      chipFill = Theme.of(ancestor).colorScheme.surface;
      return false;
    }
    return true;
  });
  if (chipFill != null) return chipFill;

  Color? found;
  element.visitAncestorElements((ancestor) {
    final widget = ancestor.widget;
    Color? color;
    if (widget is Material && widget.color != null) {
      color = widget.color;
    } else if (widget is ColoredBox) {
      color = widget.color;
    } else if (widget is DecoratedBox) {
      final decoration = widget.decoration;
      if (decoration is BoxDecoration) color = decoration.color;
    } else if (widget is Scaffold && widget.backgroundColor != null) {
      color = widget.backgroundColor;
    }
    if (color != null && color.a >= 0.85) {
      found = color;
      return false;
    }
    return true;
  });
  return found;
}
