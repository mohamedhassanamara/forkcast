import 'package:flutter/services.dart';
import 'package:forkcast/domain/label/label_parser.dart';

/// Reads the nutrition table in a photo. Everything happens on the phone.
abstract interface class LabelReader {
  /// Null when the photo shows no nutrition table.
  Future<LabelRead?> read(Uint8List photo);
}

/// A text reader on the phone (`LabelText`: Apple Vision in
/// `ios/Runner/AppDelegate.swift`, ML Kit in `android/…/LabelText.kt`), then
/// [parseLabel].
class DeviceLabelReader implements LabelReader {
  static const _channel = MethodChannel('forkcast/label');

  /// Side of the photo it asks for: small print needs more than a dish does.
  static const side = 2400;

  @override
  Future<LabelRead?> read(Uint8List photo) async {
    final latin = await _look(photo, arabic: false);
    final first = parseLabel(latin);
    if (first != null && first.mains == 4 && first.check.isEmpty) return first;
    // A second look for Arabic, which costs accuracy on Latin labels.
    final second = parseLabel(mergeLooks(latin, await _look(photo, arabic: true)));
    if (first == null || second == null) return first ?? second;
    return second.score > first.score ? second : first;
  }

  Future<List<LabelWord>> _look(Uint8List photo, {required bool arabic}) async {
    final words = await _channel.invokeListMethod<List<Object?>>('read', {'photo': photo, 'arabic': arabic});
    return [for (final w in words ?? const <List<Object?>>[]) LabelWord.of(w)];
  }
}
