
import 'package:flutter/services.dart';

import '../model/template.dart';

final characterAssets = <String, Uint8List>{};
Future<void> loadCharacterAssets(List<Template> templates) async {
  for (final template in templates) {
    for (final page in template.pages) {
      for (final layer in page.layers.where((l) => l.type == 'character')) {
        for (final path in [layer.path, layer.ornament]) {
          if (path != null && !characterAssets.containsKey(path)) {
            characterAssets[path] = (await rootBundle.load(path)).buffer
                .asUint8List();
          }
        }
      }
    }
  }
}
