import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:mano_a_mano/core/media/image_processing.dart';

Uint8List _jpeg(int w, int h, {bool withExif = false}) {
  final im = img.Image(width: w, height: h);
  img.fill(im, color: img.ColorRgb8(31, 90, 68));
  img.fillRect(im, x1: 0, y1: 0, x2: w ~/ 2, y2: h ~/ 2, color: img.ColorRgb8(240, 230, 210));
  if (withExif) {
    im.exif.imageIfd['Make'] = 'CamaraDePrueba';
    im.exif.imageIfd['Software'] = 'ConUbicacion';
  }
  return img.encodeJpg(im);
}

final _blurhashChars = RegExp(r'^[0-9A-Za-z#$%*+,.:;=?@\[\]^_{|}~-]{6,100}$');

void main() {
  test('foto horizontal grande: detalle ≤1600, miniatura ≤720, proporción real', () {
    final r = processStoryImageSync(_jpeg(3000, 2000));
    final full = img.decodeJpg(r.full)!;
    final thumb = img.decodeJpg(r.thumb)!;
    expect(full.width, 1600);
    expect(full.height, closeTo(1067, 1));
    expect(thumb.width, 720);
    expect(r.aspectRatio, 1.5);
    expect(r.thumb.lengthInBytes, lessThan(r.full.lengthInBytes));
  });

  test('foto vertical: limita por el lado más largo', () {
    final r = processStoryImageSync(_jpeg(1200, 2400));
    final full = img.decodeJpg(r.full)!;
    expect(full.height, 1600);
    expect(full.width, 800);
    expect(r.aspectRatio, 0.5);
  });

  test('foto chica no se agranda', () {
    final r = processStoryImageSync(_jpeg(400, 300));
    expect(img.decodeJpg(r.full)!.width, 400);
  });

  test('blurhash válido para la base de datos', () {
    final r = processStoryImageSync(_jpeg(800, 600));
    expect(_blurhashChars.hasMatch(r.blurHash), isTrue, reason: r.blurHash);
  });

  test('se eliminan los metadatos EXIF (privacidad)', () {
    final input = _jpeg(800, 600, withExif: true);
    expect(img.decodeJpgExif(input)!.isEmpty, isFalse, reason: 'el archivo de prueba tiene EXIF');
    final r = processStoryImageSync(input);
    expect(img.decodeJpgExif(r.full)?.isEmpty ?? true, isTrue);
    expect(img.decodeJpgExif(r.thumb)?.isEmpty ?? true, isTrue);
  });

  test('avatar: cuadrado, ≤512 y sin EXIF', () {
    final out = processAvatarSync(_jpeg(1000, 700, withExif: true));
    final im = img.decodeJpg(out)!;
    expect(im.width, 512);
    expect(im.height, 512);
    expect(img.decodeJpgExif(out)?.isEmpty ?? true, isTrue);
  });

  test('archivo que no es imagen: error claro', () {
    expect(
      () => processStoryImageSync(Uint8List.fromList([1, 2, 3, 4])),
      throwsA(isA<ImageProcessingException>()),
    );
  });
}
