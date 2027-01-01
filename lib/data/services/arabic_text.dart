import 'dart:isolate';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_litert/flutter_litert.dart';
import 'package:forkcast/domain/label/label_parser.dart';
import 'package:forkcast/domain/label/text_lines.dart';

/// Reads Arabic in a photo on Android, whose own reader knows Latin letters
/// only. PaddleOCR's models (see `assets/ml/SOURCES.md`): one finds the lines
/// of text, the other reads them.
class ArabicText {
  static const finder = 'assets/ml/text_finder.tflite';
  static const reader = 'assets/ml/arabic_reader.tflite';
  static const alphabet = 'assets/ml/arabic_reader.txt';

  /// More lines than this is mostly small print around the table.
  static const _most = 140;

  /// Loaded for one photo and let go: labels are read now and then.
  Future<List<LabelWord>> read(Uint8List photo) async {
    final codec = await ui.instantiateImageCodec(photo);
    final image = (await codec.getNextFrame()).image;
    codec.dispose();
    final pixels = Pixels((await image.toByteData())!.buffer.asUint8List(), image.width, image.height);
    image.dispose();
    final letters = (await rootBundle.loadString(alphabet)).trimRight().split('\n');
    final find = await _load(finder);
    try {
      final read = await _load(reader);
      try {
        final (a, b) = (find.address, read.address);
        return await Isolate.run(() => _read(pixels, letters, Interpreter.fromAddress(a), Interpreter.fromAddress(b)));
      } finally {
        read.close();
      }
    } finally {
      find.close();
    }
  }

  static Future<Interpreter> _load(String model) => Interpreter.fromAsset(
        model,
        options: InterpreterOptions()
          ..threads = 2
          ..addDelegate(XNNPackDelegate(options: XNNPackDelegateOptions(numThreads: 2))),
      );

  static Float32List _run(Interpreter net, Float32List input) {
    net.getInputTensor(0).data = input.buffer.asUint8List();
    net.invoke();
    return Uint8List.fromList(net.getOutputTensor(0).data).buffer.asFloat32List();
  }

  static List<LabelWord> _read(Pixels photo, List<String> letters, Interpreter find, Interpreter read) {
    List<Glyph> look(TextLine l) => TextLines.glyphs(_run(read, TextLines.readInput(photo, l)), letters, l);
    var lines = TextLines.lines(_run(find, TextLines.findInput(photo)), photo.width, photo.height)
      // Ingredients and addresses.
      ..removeWhere((l) => l.width > 20 * l.height)
      ..sort((a, b) => b.height.compareTo(a.height));
    lines = lines.take(_most).toList();

    // Upside down? The way that reads better on a few long lines is right.
    final long = ([...lines]..sort((a, b) => (b.width / b.height).compareTo(a.width / a.height))).take(8);
    double sureness(Iterable<TextLine> l) => l.fold(0, (t, l) => t + TextLines.sureness(look(l)));
    if (sureness(long.map((l) => l.upsideDown)) > sureness(long)) lines = [for (final l in lines) l.upsideDown];

    final out = <LabelWord>[];
    for (final l in lines) {
      final g = look(l);
      if (TextLines.sureness(g) >= .5) out.addAll(TextLines.words(l, g, look));
    }
    return out;
  }
}
