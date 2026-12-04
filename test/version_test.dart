import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:qawalib/build_info.dart';

void main() {
  test('settings version matches pubspec', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    final match = RegExp(
      r'^version:\s*(\S+)',
      multiLine: true,
    ).firstMatch(pubspec);
    expect(match, isNotNull);
    expect(kAppVersionLabel, match!.group(1));
    expect(kAppVersionName, '0.6.0');
    expect(kAppVersionLabel.startsWith('$kAppVersionName+'), isTrue);
  });
}
