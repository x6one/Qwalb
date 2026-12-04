import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';

import '../model/project.dart';

class ProjectStore {
  ProjectStore({this.overrideDirectory});

  final Directory? overrideDirectory;
  Future<void> _queue = Future.value();

  Future<Directory> get directory async {
    if (overrideDirectory != null) {
      return overrideDirectory!.create(recursive: true);
    }
    final root = await getApplicationDocumentsDirectory();
    return Directory('${root.path}/qawalib').create(recursive: true);
  }

  Future<void> save(Project project) {
    final result = _queue.catchError((_) {}).then((_) async {
      final dir = await directory;
      await _writeMedia(dir, project);
      final target = File('${dir.path}/${project.id}.json');
      final temp = File('${target.path}.tmp');
      await temp.writeAsString(jsonEncode(project.toJson()), flush: true);
      await temp.rename(target.path);
    });
    _queue = result;
    return result;
  }

  Future<void> _writeMedia(Directory dir, Project project) async {
    final media = Directory('${dir.path}/media/${project.id}');
    if (project.backgroundDirty && project.backgroundBytes != null) {
      await media.create(recursive: true);
      final name = 'background-${DateTime.now().microsecondsSinceEpoch}.jpg';
      final file = File('${media.path}/$name');
      await file.writeAsBytes(_jpeg(project.backgroundBytes!), flush: true);
      project.backgroundPath = 'media/${project.id}/$name';
      project.backgroundDirty = false;
    }
    for (final entry in project.entries) {
      if (entry.sourceDirty && entry.sourceBytes != null) {
        await media.create(recursive: true);
        final name =
            '${entry.id}-${DateTime.now().microsecondsSinceEpoch}.source';
        await File(
          '${media.path}/$name',
        ).writeAsBytes(entry.sourceBytes!, flush: true);
        entry.sourcePath = 'media/${project.id}/$name';
        entry.sourceDirty = false;
      }
      if (!entry.photoDirty || entry.photoBytes == null) continue;
      await media.create(recursive: true);
      final stamp = DateTime.now().microsecondsSinceEpoch;
      final photoName = '${entry.id}-$stamp.jpg';
      final thumbName = '${entry.id}-$stamp.thumb.jpg';
      await File(
        '${media.path}/$photoName',
      ).writeAsBytes(_jpeg(entry.photoBytes!), flush: true);
      await File(
        '${media.path}/$thumbName',
      ).writeAsBytes(_thumb(entry.photoBytes!), flush: true);
      entry.photoPath = 'media/${project.id}/$photoName';
      entry.thumbPath = 'media/${project.id}/$thumbName';
      entry.photoDirty = false;
    }
  }

  Uint8List _jpeg(Uint8List bytes) {
    try {
      final decoded = img.decodeImage(bytes);
      if (decoded == null) return bytes;
      return Uint8List.fromList(img.encodeJpg(decoded, quality: 86));
    } catch (_) {
      return bytes;
    }
  }

  Uint8List _thumb(Uint8List bytes) {
    try {
      final decoded = img.decodeImage(bytes);
      if (decoded == null) return bytes;
      final resized = img.copyResize(decoded, width: 160);
      return Uint8List.fromList(img.encodeJpg(resized, quality: 70));
    } catch (_) {
      return bytes;
    }
  }

  Future<void> hydrate(Project project) async {
    final dir = await directory;
    Future<Uint8List?> read(String? relative) async {
      if (relative == null || relative.isEmpty) return null;
      final file = File('${dir.path}/$relative');
      if (!await file.exists()) return null;
      return file.readAsBytes();
    }

    project.backgroundBytes ??= await read(project.backgroundPath);
    for (final entry in project.entries) {
      entry.photoBytes ??= await read(entry.photoPath);
      entry.sourceBytes ??= await read(entry.sourcePath);
    }
  }

  Future<List<Project>> list() async {
    await _queue.catchError((_) {});
    final dir = await directory;
    final files = await dir
        .list()
        .where((entity) => entity.path.endsWith('.json'))
        .toList();
    final result = <Project>[];
    for (final file in files) {
      try {
        result.add(
          Project.fromJson(
            jsonDecode(await File(file.path).readAsString())
                as Map<String, dynamic>,
          ),
        );
      } catch (_) {
        // Keep unreadable files on disk for recovery.
      }
    }
    result.sort((a, b) => b.id.compareTo(a.id));
    return result;
  }

  Future<Project> duplicate(Project source) async {
    await hydrate(source);
    final copy = Project(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      template: source.template,
      heading: source.heading.trim().isEmpty
          ? 'نسخة'
          : '${source.heading} — نسخة',
      fixedText: source.fixedText,
      message: source.message,
      outline: source.outline,
      blankNames: source.blankNames,
      cropMarks: source.cropMarks,
      copies: source.copies,
      nameScale: source.nameScale,
      entries: [
        for (final entry in source.entries)
          Entry(
            name: entry.name,
            detail: entry.detail,
            photoBytes: entry.photoBytes,
            photoDirty: entry.photoBytes != null,
            sourceBytes: entry.sourceBytes,
            sourceDirty: entry.sourceBytes != null,
            fitWarning: entry.fitWarning,
            automaticFaceFit: entry.automaticFaceFit,
            faceOutline: entry.faceOutline,
            zoom: entry.zoom,
            dx: entry.dx,
            dy: entry.dy,
          ),
      ],
      backgroundBytes: source.backgroundBytes,
      backgroundDirty: source.backgroundBytes != null,
    );
    await save(copy);
    return copy;
  }

  Future<void> remove(String id) async {
    await _queue.catchError((_) {});
    final dir = await directory;
    final file = File('${dir.path}/$id.json');
    if (await file.exists()) await file.delete();
    final media = Directory('${dir.path}/media/$id');
    if (await media.exists()) await media.delete(recursive: true);
  }

  Future<Set<String>> favorites() async {
    final file = File('${(await directory).path}/favorites');
    if (!await file.exists()) return {};
    final decoded = jsonDecode(await file.readAsString());
    return Set<String>.from(decoded as List);
  }

  Future<void> saveFavorites(Set<String> ids) async {
    final file = File('${(await directory).path}/favorites');
    await file.writeAsString(jsonEncode(ids.toList()), flush: true);
  }

  Future<bool> onboardingSeen() async {
    return File('${(await directory).path}/onboarding-seen').exists();
  }

  Future<void> markOnboardingSeen() async {
    final file = File('${(await directory).path}/onboarding-seen');
    await file.writeAsString('1', flush: true);
  }
}

ProjectStore store = ProjectStore();
