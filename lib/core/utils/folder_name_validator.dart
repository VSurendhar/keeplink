import 'package:flutter/widgets.dart';
import 'package:keep_links/core/utils/app_defaults.dart';

class FolderNameValidator {
  /// Counts visible characters, so an emoji is one character.
  static String? validate(String name) {
    if (name.isEmpty ||
        name.characters.length > AppDefaults.folderNameMaxLength) {
      return 'Folder name must be between 1 and ${AppDefaults.folderNameMaxLength} characters';
    }
    return null;
  }
}
