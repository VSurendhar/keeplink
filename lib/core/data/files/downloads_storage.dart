import 'dart:io';

import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

/// Android only. Errors aren't caught here; the business layer handles them.
@lazySingleton
class DownloadsStorage {
  static const permissionDeniedCode = 'permission_denied';

  static const _channel = MethodChannel('keep_links/downloads');

  bool get isSupported => Platform.isAndroid;

  Future<void> createExportFolder() =>
      _channel.invokeMethod<void>('createExportFolder');

  Future<void> saveExport(String fileName, String sourcePath) =>
      _channel.invokeMethod<void>('saveExport', {
        'fileName': fileName,
        'sourcePath': sourcePath,
      });

  Future<String?> pickZip() => _channel.invokeMethod<String>('pickZip');
}
