import 'dart:convert';

import 'package:flutter/services.dart';

import '../model/template.dart';

Future<List<Template>> loadCatalog() async {
  final raw = jsonDecode(await rootBundle.loadString('assets/templates/catalog.json'))
      as Map<String, dynamic>;
  return (raw['templates'] as List)
      .map((item) => Template.fromJson(item as Map<String, dynamic>))
      .toList();
}
