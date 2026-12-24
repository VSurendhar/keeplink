import 'dart:io';

import 'package:keep_links/features/logger/logger.dart';

/// Deletes [file] if it is there.
///
/// Failures are only logged, so the result of the work that used the file isn't
/// replaced.
Future<void> deleteTemporaryFile(File file) async {
  try {
    if (await file.exists()) await file.delete();
  } catch (e, st) {
    logError('Failed to delete ${file.path}', e, stackTrace: st);
  }
}
