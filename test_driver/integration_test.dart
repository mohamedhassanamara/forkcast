import 'dart:io';

import 'package:integration_test/integration_test_driver_extended.dart';

/// Saves screenshots from integration_test/screenshots_test.dart:
/// "light/today" → website/src/assets/screenshots/light/today.png,
/// "tour/…" → docs/screenshots/tour/….png.
Future<void> main() => integrationDriver(
      onScreenshot: (name, bytes, [args]) async {
        final path = name.startsWith('tour/') ? 'docs/screenshots/$name.png' : 'website/src/assets/screenshots/$name.png';
        File(path)
          ..createSync(recursive: true)
          ..writeAsBytesSync(bytes);
        return true;
      },
    );
