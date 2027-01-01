import 'package:flutter/foundation.dart';

/// Words that differ between the two phones.
abstract final class Phone {
  static bool get isAndroid => defaultTargetPlatform == TargetPlatform.android;

  /// Where health data lives.
  static String get health => isAndroid ? 'Health Connect' : 'Apple Health';

  static String get connectHealth => isAndroid ? 'Use Health Connect' : 'Connect Apple Health';

  /// Who asks for permissions.
  static String get system => isAndroid ? 'Android' : 'iOS';

  static String get name => isAndroid ? 'phone' : 'iPhone';
}
