import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data' show Float32List;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_litert/flutter_litert.dart';
import 'package:forkcast/domain/photo/dish_guess.dart';
import 'package:image_picker/image_picker.dart';

/// Names the foods in a photo. Everything happens on the phone.
abstract interface class DishRecognizer {
  /// One spot for each food; a single one when the photo shows one thing.
  Future<List<FoodSpot>> recognize(Uint8List photo);
}

/// Meta's PE-Core S turns the photo into a vector, which is compared with the
/// names of the foods (see `assets/ml/SOURCES.md`).
class LiteRtDishRecognizer implements DishRecognizer {
  static const model = 'assets/ml/pe_core_s.tflite';
  static const index = 'assets/ml/photo_foods.json';
  static const vectors = 'assets/ml/photo_foods.bin';

  /// Side of the square picture the model looks at.
  static const side = 384;

  /// Copies of the model that share the looks at a photo, and threads for each.
  /// On Android more than two threads don't help, but a second copy more than
  /// halves the wait.
  static final _workers = Platform.isAndroid ? 2 : 1;
  static final _threads = Platform.isAndroid ? 2 : 4;

  Future<(List<Interpreter>, PhotoIndex)>? _loaded;
  Future<void> _last = Future.value();

  Future<(List<Interpreter>, PhotoIndex)> _load() async {
    final bytes = await rootBundle.load(vectors);
    final foods = PhotoIndex.parse(await rootBundle.loadString(index), bytes.buffer.asInt8List(bytes.offsetInBytes, bytes.lengthInBytes));
    InterpreterOptions options() => InterpreterOptions()
      ..threads = _threads
      // Many times faster, and not on unless asked for.
      ..addDelegate(XNNPackDelegate(options: XNNPackDelegateOptions(numThreads: _threads)));
    return ([for (var i = 0; i < _workers; i++) await Interpreter.fromAsset(model, options: options())], foods);
  }

  @override
  Future<List<FoodSpot>> recognize(Uint8List photo) async {
    final (pictures, areas) = await rgbSquares(photo, side);
    final (List<Interpreter> nets, PhotoIndex foods) = await (_loaded ??= _load()).onError((e, s) {
      _loaded = null; // Try again next time.
      return Error.throwWithStackTrace(e!, s);
    });
    // One photo at a time: each model has a single workspace.
    final share = (pictures.length / nets.length).ceil();
    final run = _last.then((_) async => [
          for (final part in await Future.wait([
            for (final (i, net) in nets.indexed) _embed(net.address, pictures.skip(i * share).take(share).toList()),
          ]))
            ...part,
        ]);
    _last = run.then<void>((_) {}, onError: (_) {});
    return foods.spots(await run, areas);
  }

  /// Away from the main isolate, so the screen stays smooth.
  static Future<List<Float32List>> _embed(int address, List<Uint8List> pictures) => Isolate.run(() {
        final net = Interpreter.fromAddress(address);
        final pixels = Float32List(side * side * 3);
        Float32List look(Uint8List rgb) {
          for (var i = 0; i < rgb.length; i++) {
            pixels[i] = rgb[i].toDouble();
          }
          net.getInputTensor(0).data = pixels.buffer.asUint8List();
          net.invoke();
          return Uint8List.fromList(net.getOutputTensor(0).data).buffer.asFloat32List();
        }

        return [for (final rgb in pictures) look(rgb)];
      });

  void close() => _last.whenComplete(() async {
        for (final net in (await _loaded)?.$1 ?? const <Interpreter>[]) {
          net.close();
        }
      }).ignore();
}

/// The parts of a photo to look at, each as [side] × [side] RGB bytes.
Future<(List<Uint8List>, List<PhotoArea>)> rgbSquares(Uint8List photo, int side) async {
  final codec = await ui.instantiateImageCodec(photo);
  final image = (await codec.getNextFrame()).image;
  codec.dispose();
  final areas = photoAreas(image.width, image.height);
  final out = [for (final a in areas) await _rgb(image, a, side)];
  image.dispose();
  return (out, areas);
}

Future<Uint8List> _rgb(ui.Image photo, PhotoArea area, int side) async {
  var from = ui.Rect.fromLTRB(area.left * photo.width, area.top * photo.height, area.right * photo.width, area.bottom * photo.height);
  // Halve step by step: one big jump skips pixels, and the model notices.
  var size = side;
  while (size * 2 < from.longestSide) {
    size *= 2;
  }
  var image = photo;
  for (; size >= side; size ~/= 2) {
    final smaller = await _resized(image, from, size);
    if (image != photo) image.dispose();
    image = smaller;
    from = ui.Rect.fromLTWH(0, 0, size.toDouble(), size.toDouble());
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

Future<ui.Image> _resized(ui.Image image, ui.Rect from, int side) async {
  final recorder = ui.PictureRecorder();
  ui.Canvas(recorder).drawImageRect(image, from, ui.Rect.fromLTWH(0, 0, side.toDouble(), side.toDouble()), ui.Paint()..filterQuality = ui.FilterQuality.low);
  final picture = recorder.endRecording();
  final out = await picture.toImage(side, side);
  picture.dispose();
  return out;
}

/// Takes or picks one photo. Null when the user changes their mind.
abstract interface class PhotoSource {
  Future<Uint8List?> take({required bool camera, double side});
}

class DevicePhotoSource implements PhotoSource {
  final _picker = ImagePicker();

  @override
  Future<Uint8List?> take({required bool camera, double side = 1024}) async {
    final file = await _picker.pickImage(
      source: camera ? ImageSource.camera : ImageSource.gallery,
      maxWidth: side,
      maxHeight: side,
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
