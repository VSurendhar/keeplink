import 'dart:io';

import 'package:flutter/services.dart';
import 'package:injectable/injectable.dart';

/// Files in the public `Downloads/keep_links/exports/` folder, and the ZIP file
/// picker. Android only; the Kotlin side is in `MainActivity.kt`.
///
/// Errors are not caught here: callers in the business layer handle them.
@lazySingleton
class DownloadsStorage {
  /// The [PlatformException.code] when the storage permission is refused.
  static const permissionDeniedCode = 'permission_denied';

  static const _channel = MethodChannel('keep_links/downloads');

  bool get isSupported => Platform.isAndroid;

  /// Creates the export folder if it is missing. On Android 9 and older it does
  /// nothing until the storage permission is granted.
  Future<void> createExportFolder() =>
      _channel.invokeMethod<void>('createExportFolder');

  /// Copies the file at [sourcePath] into the export folder as [fileName],
  /// creating the folder if it is missing. On Android 9 and older it asks for
  /// the storage permission.
  Future<void> saveExport(String fileName, String sourcePath) =>
      _channel.invokeMethod<void>('saveExport', {
        'fileName': fileName,
        'sourcePath': sourcePath,
      });

  /// Lets the user pick a ZIP file, starting at Downloads. Returns the path of
  /// a temporary copy of it, or `null` if the user cancelled.
  Future<String?> pickZip() => _channel.invokeMethod<String>('pickZip');
}
