import 'package:flutter/foundation.dart';

class BuildConfig {
  static bool isDevelopmentBuild = false;

  static const String mixpanelToken = String.fromEnvironment('MIXPANEL_TOKEN');

  static bool get isDeveloperOrDebug => (isDevelopmentBuild || kDebugMode);
}
