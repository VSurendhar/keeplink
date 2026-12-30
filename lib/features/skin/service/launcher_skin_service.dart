import 'dart:io';

import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';
import 'package:keep_links/core/data/hive/models/app_settings.dart';

@lazySingleton
class LauncherSkinService {
  static const _channel = MethodChannel('keep_links/skin');

  /// Android only. The icon changes when the app is left, the splash screen
  /// (Android 12+) from the next launch.
  Future<void> setSkin(AppSkin skin) async {
    if (!Platform.isAndroid) return;
    await _channel.invokeMethod<void>('setSkin', {'skin': skin.name});
  }
}
