import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data' show Float32List;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_litert/flutter_litert.dart';
import 'package:forkcast/domain/photo/dish_guess.dart';
import 'package:image_picker/image_picker.dart';

/// Names the dish in a photo. Everything happens on the phone.
abstract interface class DishRecognizer {
  Future<List<DishGuess>> recognize(Uint8List photo);
}

/// Meta's PE-Core S turns the photo into a vector, which is compared with the
/// names of the foods (see `assets/ml/SOURCES.md`).
class LiteRtDishRecognizer implements DishRecognizer {
  static const model = 'assets/ml/pe_core_s.tflite';
  static const index = 'assets/ml/photo_foods.json';
  static const vectors = 'assets/ml/photo_foods.bin';

  /// Side of the square picture the model looks at.
  static const side = 384;

  Future<(Interpreter, PhotoIndex)>? _loaded;
  Future<void> _last = Future.value();

  Future<(Interpreter, PhotoIndex)> _load() async {
    final bytes = await rootBundle.load(vectors);
    final foods = PhotoIndex.parse(await rootBundle.loadString(index), bytes.buffer.asInt8List(bytes.offsetInBytes, bytes.lengthInBytes));
    return (await Interpreter.fromAsset(model, options: InterpreterOptions()..threads = 4), foods);
  }

  @override
  Future<List<DishGuess>> recognize(Uint8List photo) async {
    final rgb = await rgbSquare(photo, side);
    final (Interpreter net, PhotoIndex foods) = await (_loaded ??= _load()).onError((e, s) {
      _loaded = null; // Try again next time.
      return Error.throwWithStackTrace(e!, s);
    });
    // One photo at a time: the model has a single workspace.
    final run = _last.then((_) => _embed(net.address, rgb));
    _last = run.then<void>((_) {}, onError: (_) {});
    return foods.rank(await run);
  }

  /// Away from the main isolate, so the screen stays smooth.
  static Future<Float32List> _embed(int address, Uint8List rgb) => Isolate.run(() {
        final net = Interpreter.fromAddress(address);
        final pixels = Float32List(rgb.length);
        for (var i = 0; i < rgb.length; i++) {
          pixels[i] = rgb[i].toDouble();
        }
        net.getInputTensor(0).data = pixels.buffer.asUint8List();
        net.invoke();
        final out = Uint8List.fromList(net.getOutputTensor(0).data);
        return out.buffer.asFloat32List();
      });

  void close() => _last.whenComplete(() => _loaded?.then((l) => l.$1.close()).ignore()).ignore();
}

/// The whole photo as [side] × [side] RGB bytes.
Future<Uint8List> rgbSquare(Uint8List photo, int side) async {
  final codec = await ui.instantiateImageCodec(photo);
  var image = (await codec.getNextFrame()).image;
  codec.dispose();
  // Halve step by step: one big jump skips pixels, and the model notices.
  var size = side;
  while (size * 2 < math.max(image.width, image.height)) {
    size *= 2;
  }
  for (; size >= side; size ~/= 2) {
    final smaller = await _resized(image, size);
    image.dispose();
    image = smaller;
  }
  final rgba = (await image.toByteData())!.buffer.asUint8List();
  image.dispose();
  final rgb = Uint8List(side * side * 3);
  for (var i = 0, o = 0; i < rgba.length; i += 4) {
    rgb[o++] = rgba[i];
    rgb[o++] = rgba[i + 1];
    rgb[o++] = rgba[i + 2];
  }
  return rgb;
}

Future<ui.Image> _resized(ui.Image image, int side) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawImageRect(
    image,
    ui.Rect.fromLTWH(0, 0, image.width.toDouble(), image.height.toDouble()),
    ui.Rect.fromLTWH(0, 0, side.toDouble(), side.toDouble()),
    ui.Paint()..filterQuality = ui.FilterQuality.low,
  );
  final picture = recorder.endRecording();
  final out = await picture.toImage(side, side);
  picture.dispose();
  return out;
}

/// Takes or picks one photo. Null when the user changes their mind.
abstract interface class PhotoSource {
  Future<Uint8List?> take({required bool camera});
}

class DevicePhotoSource implements PhotoSource {
  final _picker = ImagePicker();

  @override
  Future<Uint8List?> take({required bool camera}) async {
    final file = await _picker.pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: 1024,
      maxHeight: 1024,
      requestFullMetadata: false,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    // The picker leaves a copy behind; the photo is not kept.
    try {
      await File(file.path).delete();
    } on FileSystemException {
      // The system clears its temporary files anyway.
    }
    return bytes;
  }
}
