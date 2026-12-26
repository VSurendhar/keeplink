import 'dart:io';

import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:keep_links/core/data/hive/models/app_settings.dart';

/// Matches the app icon and the system splash screen to the skin. Android only;
/// the Kotlin side is in `MainActivity.kt`.
///
/// Errors are not caught here: callers in the business layer handle them.
@lazySingleton
class LauncherSkinService {
  static const _channel = MethodChannel('keep_links/skin');

  /// The icon changes when the app is left, the splash screen (Android 12 and
  /// newer) from the next launch.
  Future<void> setSkin(AppSkin skin) async {
    if (!Platform.isAndroid) return;
    await _channel.invokeMethod<void>('setSkin', {'skin': skin.name});
  }
}
