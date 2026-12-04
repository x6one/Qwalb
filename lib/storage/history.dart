import 'dart:convert';

import '../model/project.dart';

/// Undo stack that groups a run of text keystrokes into one step.
class EditHistory {
  final List<String> _past = [];
  final List<String> _future = [];
  String? _textBaseline;
  int generation = 0;

  bool get canUndo => _past.isNotEmpty || _textBaseline != null;
  bool get canRedo => _future.isNotEmpty;

  void textEdit(Project beforeMutation) {
    _textBaseline ??= jsonEncode(beforeMutation.toJson());
    _future.clear();
  }

  void discrete(Project before) {
    if (_textBaseline != null) {
      _past.add(_textBaseline!);
      _textBaseline = null;
    }
    _past.add(jsonEncode(before.toJson()));
    if (_past.length > 40) _past.removeAt(0);
    _future.clear();
  }

  Project? undo(Project current) {
    if (_textBaseline != null) {
      final restored = Project.fromJson(
        jsonDecode(_textBaseline!) as Map<String, dynamic>,
      );
      _future.add(jsonEncode(current.toJson()));
      _textBaseline = null;
      generation++;
      _keepMedia(current, restored);
      return restored;
    }
    if (_past.isEmpty) return null;
    _future.add(jsonEncode(current.toJson()));
    final restored = Project.fromJson(
      jsonDecode(_past.removeLast()) as Map<String, dynamic>,
    );
    generation++;
    _keepMedia(current, restored);
    return restored;
  }

  Project? redo(Project current) {
    if (_future.isEmpty) return null;
    if (_textBaseline != null) {
      _past.add(_textBaseline!);
      _textBaseline = null;
    }
    _past.add(jsonEncode(current.toJson()));
    final restored = Project.fromJson(
      jsonDecode(_future.removeLast()) as Map<String, dynamic>,
    );
    generation++;
    _keepMedia(current, restored);
    return restored;
  }

  void _keepMedia(Project from, Project to) {
    final byId = {for (final entry in from.entries) entry.id: entry};
    for (final entry in to.entries) {
      final previous = byId[entry.id];
      if (previous == null) continue;
      entry.photoBytes ??= previous.photoBytes;
      if (entry.photoPath == previous.photoPath) {
        entry.photoDirty = previous.photoDirty;
      }
    }
    if (to.backgroundPath == from.backgroundPath) {
      to.backgroundBytes ??= from.backgroundBytes;
      to.backgroundDirty = from.backgroundDirty;
    }
  }
}
