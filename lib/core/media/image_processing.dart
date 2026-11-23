import 'package:blurhash_dart/blurhash_dart.dart';
import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

/// Resultado de preparar una foto en el teléfono antes de subirla.
class ProcessedImage {
  const ProcessedImage({
    required this.full,
    required this.thumb,
    required this.blurHash,
    required this.aspectRatio,
  });

  /// JPEG de hasta [fullMaxSide] px (pantalla de detalle).
  final Uint8List full;

  /// JPEG de hasta [thumbMaxSide] px de ancho (tarjetas del feed).
  final Uint8List thumb;

  /// Vista previa difuminada (~30 caracteres) para mostrar mientras carga.
  final String blurHash;

  /// Ancho / alto, para reservar el espacio exacto y evitar saltos.
  final double aspectRatio;
}

class ImageProcessingException implements Exception {
  const ImageProcessingException(this.message);
  final String message;
  @override
  String toString() => message;
}

const fullMaxSide = 1600;
const thumbMaxSide = 720;
const avatarSide = 512;

/// Corre en un isolate para no trabar la interfaz.
Future<ProcessedImage> processStoryImage(Uint8List bytes) => compute(processStoryImageSync, bytes);

Future<Uint8List> processAvatar(Uint8List bytes) => compute(processAvatarSync, bytes);

img.Image _decodeClean(Uint8List bytes) {
  final decoded = img.decodeImage(bytes);
  if (decoded == null) {
    throw const ImageProcessingException('No pudimos leer la imagen. Probá con otra (JPG, PNG o WebP).');
  }
  // Aplica la rotación de la cámara y descarta TODOS los metadatos EXIF
  // (incluida la ubicación GPS), que no deben publicarse.
  final oriented = img.bakeOrientation(decoded);
  oriented.exif = img.ExifData();
  return oriented;
}

img.Image _fit(img.Image src, int maxSide) {
  final longest = src.width > src.height ? src.width : src.height;
  if (longest <= maxSide) return src;
  return src.width >= src.height
      ? img.copyResize(src, width: maxSide, interpolation: img.Interpolation.average)
      : img.copyResize(src, height: maxSide, interpolation: img.Interpolation.average);
}

@visibleForTesting
ProcessedImage processStoryImageSync(Uint8List bytes) {
  final src = _decodeClean(bytes);
  final full = _fit(src, fullMaxSide);
  final thumb = _fit(src, thumbMaxSide);
  final tiny = img.copyResize(src, width: 32, height: (32 * src.height / src.width).round().clamp(1, 96));
  return ProcessedImage(
    full: img.encodeJpg(full, quality: 82),
    thumb: img.encodeJpg(thumb, quality: 78),
    blurHash: BlurHash.encode(tiny, numCompX: 4, numCompY: 3).hash,
    aspectRatio: double.parse((src.width / src.height).clamp(0.5, 2.0).toStringAsFixed(3)),
  );
}

@visibleForTesting
Uint8List processAvatarSync(Uint8List bytes) {
  final src = _decodeClean(bytes);
  final side = src.width < src.height ? src.width : src.height;
  final square = img.copyCrop(
    src,
    x: (src.width - side) ~/ 2,
    y: (src.height - side) ~/ 2,
    width: side,
    height: side,
  );
  final out = side > avatarSide ? img.copyResize(square, width: avatarSide) : square;
  return img.encodeJpg(out, quality: 85);
}
