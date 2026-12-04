import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'screens/opening_screen.dart';
import 'settings/preferences.dart';
import 'theme/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const QawalibApp());
}

class QawalibApp extends StatefulWidget {
  const QawalibApp({super.key});

  @override
  State<QawalibApp> createState() => _QawalibAppState();
}

class _QawalibAppState extends State<QawalibApp> {
  @override
  void initState() {
    super.initState();
    preferences.addListener(_rebuild);
    preferences.load();
  }

  @override
  void dispose() {
    preferences.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final dark = preferences.themeMode == ThemeMode.dark ||
        (preferences.themeMode == ThemeMode.system &&
            MediaQuery.platformBrightnessOf(context) == Brightness.dark);
    SystemChrome.setSystemUIOverlayStyle(dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark);
    return MaterialApp(
      title: 'قوالب',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: buildQawalibTheme(Brightness.light),
      darkTheme: buildQawalibTheme(Brightness.dark),
      themeMode: preferences.themeMode,
      home: const OpeningScreen(),
    );
  }
}
