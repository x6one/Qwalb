
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;

const _channel = MethodChannel('qawalib/face');
Future<({Uint8List bytes, bool detected})> prepareFace(Uint8List bytes) async {
  final result = await _channel.invokeMapMethod<String, dynamic>(
    'prepare',
    bytes,
  );
  if (result == null) throw StateError('Face processing unavailable');
  return (
    bytes: result['bytes'] as Uint8List,
    detected: result['detected'] as bool,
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
