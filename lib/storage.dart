import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import 'model.dart';

class ProjectStore {
  Future<void> _queue = Future.value();
  Future<Directory> get directory async {
    final root = await getApplicationDocumentsDirectory();
    return Directory('${root.path}/qawalib').create(recursive: true);
  }

  Future<void> save(Project project) {
    final snapshot = jsonEncode(project.toJson());
    final result = _queue.catchError((_) {}).then((_) async {
      final dir = await directory;
      final target = File('${dir.path}/${project.id}.json');
      final temp = File('${target.path}.tmp');
      await temp.writeAsString(snapshot, flush: true);
      await temp.rename(target.path);
    });
    _queue = result;
    return result;
  }

  Future<List<Project>> list() async {
    await _queue.catchError((_) {});
    final dir = await directory;
    final files = await dir
        .list()
        .where((e) => e.path.endsWith('.json'))
        .toList();
    final result = <Project>[];
    for (final file in files) {
      try {
        result.add(
          Project.fromJson(jsonDecode(await File(file.path).readAsString())),
        );
      } catch (_) {
        /* Preserve unreadable files for recovery. */
      }
    }
    result.sort((a, b) => b.id.compareTo(a.id));
    return result;
  }

  Future<void> remove(String id) async {
    await _queue.catchError((_) {});
    final file = File('${(await directory).path}/$id.json');
    if (await file.exists()) await file.delete();
  }
}
