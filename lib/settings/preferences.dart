import 'dart:io';

import 'package:flutter/material.dart';

import '../storage/store.dart';

class Preferences extends ChangeNotifier {
  ThemeMode themeMode = ThemeMode.system;

  Future<void> load() async {
    try {
      final file = File('${(await store.directory).path}/appearance');
      if (!await file.exists()) return;
      themeMode = _decode(await file.readAsString());
      notifyListeners();
    } catch (_) {
      themeMode = ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    themeMode = mode;
    notifyListeners();
    try {
      final file = File('${(await store.directory).path}/appearance');
      await file.writeAsString(_encode(mode), flush: true);
    } catch (_) {
      // The in-memory choice still applies for this session.
    }
  }

  static ThemeMode _decode(String value) {
    switch (value.trim()) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  static String _encode(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }
}

final preferences = Preferences();
