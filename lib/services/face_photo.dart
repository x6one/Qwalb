import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;

import '../model/template.dart';
import '../model/project.dart';

const _channel = MethodChannel('qawalib/face');

({double aspect, bool character}) photoTarget(Template template) {
  final layers = template.pages.expand((page) => page.layers);
  final faces = layers.where(
    (layer) => layer.type == 'face' && layer.w > 0 && layer.h > 0,
  );
  if (faces.isNotEmpty) {
    return (aspect: faces.first.w / faces.first.h, character: true);
  }
  final photos = layers.where(
    (layer) => layer.type == 'photo' && layer.w > 0 && layer.h > 0,
  );
  return (
    aspect: photos.isEmpty ? 1 : photos.first.w / photos.first.h,
    character: false,
  );
}

Future<({Uint8List bytes, bool detected, bool aligned, String? warning})>
prepareFace(
  Uint8List bytes, {
  required double aspect,
  required bool character,
}) async {
  final result = await _channel.invokeMapMethod<String, dynamic>('prepare', {
    'bytes': bytes,
    'aspect': aspect,
    'character': character,
  });
  if (result == null || result['bytes'] is! Uint8List) {
    throw StateError('Face processing unavailable');
  }
  final warning = result['warning'] as String?;
  return (
    bytes: result['bytes'] as Uint8List,
    detected: result['detected'] == true,
    aligned: result['aligned'] == true,
    warning: warning == null || warning.isEmpty ? null : warning,
  );
}

final _lineCache = Expando<Uint8List>();
Uint8List coloringFace(Uint8List bytes) {
  final cached = _lineCache[bytes];
  if (cached != null) return cached;
  final decoded = img.decodeImage(bytes);
  if (decoded == null) return bytes;
  final image = img.gaussianBlur(
    img.grayscale(img.copyResize(decoded, width: 350)),
    radius: 1,
  );
  final edge = img.sobel(image);
  for (final pixel in edge) {
    final v = pixel.r > 38 ? 20 : 255;
    pixel.setRgb(v, v, v);
  }
  final result = Uint8List.fromList(img.encodePng(edge));
  _lineCache[bytes] = result;
  return result;
}

typedef ImportedPhoto = ({Uint8List bytes, Uint8List source, String? warning});

void assignImportedPhotos(
  Project project,
  List<ImportedPhoto?> photos, {
  int? replaceAt,
}) {
  if (photos.isEmpty) return;
  void apply(Entry entry, ImportedPhoto photo) {
    entry.photoBytes = photo.bytes;
    entry.photoDirty = true;
    entry.sourceBytes = photo.source;
    entry.sourceDirty = true;
    entry.fitWarning = photo.warning;
    entry.automaticFaceFit = true;
    entry.zoom = 1;
    entry.dx = 0;
    entry.dy = 0;
  }

  if (replaceAt != null) {
    if (photos.first != null) apply(project.entries[replaceAt], photos.first!);
    return;
  }
  final empty = project.entries
      .where((entry) => entry.photoBytes == null)
      .toList();
  for (var i = 0; i < photos.length; i++) {
    final entry = i < empty.length ? empty[i] : Entry();
    if (i >= empty.length) project.entries.add(entry);
    final photo = photos[i];
    if (photo != null) {
      apply(entry, photo);
    } else {
      entry.fitWarning = 'تعذّر قراءة الصورة ${i + 1}؛ أعد اختيارها.';
    }
  }
}
