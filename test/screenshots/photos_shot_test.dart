import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'shot_harness.dart';
import 'shot_photos.dart';

/// Writes the pictures used by the photo screenshots, to run them through the
/// real recognizers.
void main() {
  final dir = Platform.environment['PHOTOS_DIR'];
  testWidgets('pictures for the photo screens', skip: dir == null, (t) async {
    await loadShotFonts();
    File('$dir/breakfast.png').writeAsBytesSync(await breakfastPhoto(t));
    File('$dir/label.png').writeAsBytesSync(await labelPhoto(t));
  });
}
