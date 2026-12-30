import 'dart:io';
import 'dart:typed_data';

import 'package:image_cropper/image_cropper.dart';
import 'package:image_picker/image_picker.dart';
import 'package:injectable/injectable.dart';
import 'package:keep_links/core/utils/constants.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';

/// Images live in app documents, which the OS doesn't clear, and are identified
/// by file name only. Errors aren't caught here; the business layer handles
/// them.
@lazySingleton
class PreviewImageStorage {
  static const folderName = 'keep_links';

  final _picker = ImagePicker();
  final _cropper = ImageCropper();
  final _uuid = const Uuid();

  Future<Directory>? _directoryFuture;
  String? _directoryPath;

  Future<CroppedFile?> pickAndCrop(
    ImageSource source,
    KeepLinksColors colors,
  ) async {
    final picked = await _picker.pickImage(source: source);
    if (picked == null) return null;

    return _cropper.cropImage(
      sourcePath: picked.path,
      aspectRatio: const CropAspectRatio(
        ratioX: kPreviewImageAspectRatio,
        ratioY: 1,
      ),
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Crop image',
          toolbarColor: colors.background,
          toolbarWidgetColor: colors.textPrimary,
          statusBarLight: true,
          activeControlsWidgetColor: colors.primaryDark,
          lockAspectRatio: true,
        ),
        IOSUiSettings(
          title: 'Crop image',
          aspectRatioLockEnabled: true,
          resetAspectRatioEnabled: false,
          aspectRatioPickerButtonHidden: true,
        ),
      ],
    );
  }

  Future<String> store(CroppedFile croppedFile) async {
    final directory = await _directory();
    final fileName = '${_uuid.v4()}${p.extension(croppedFile.path)}';
    await File(croppedFile.path).copy(p.join(directory.path, fileName));
    return fileName;
  }

  /// Never overwrites an existing image: a taken name is replaced by a
  /// timestamp.
  Future<String> storeAs(String fileName, Uint8List bytes) async {
    final directory = await _directory();
    var name = fileName;
    var time = DateTime.now().millisecondsSinceEpoch;
    while (await File(p.join(directory.path, name)).exists()) {
      name = '${time++}${p.extension(fileName)}';
    }
    final file = File(p.join(directory.path, name));
    try {
      await file.writeAsBytes(bytes, flush: true);
    } catch (_) {
      // Don't leave a partly written image behind.
      if (await file.exists()) await file.delete();
      rethrow;
    }
    return name;
  }

  Future<String?> existingPath(String fileName) async {
    final directory = await _directory();
    final file = File(p.join(directory.path, fileName));
    return await file.exists() ? file.path : null;
  }

  Future<void> delete(String fileName) async {
    final directory = await _directory();
    final file = File(p.join(directory.path, fileName));
    if (await file.exists()) {
      await file.delete();
    }
  }

  Future<List<String>> listFileNames() async {
    final directory = await _directory();
    return directory
        .list()
        .where((entity) => entity is File)
        .map((entity) => p.basename(entity.path))
        .toList();
  }

  String? filePathFor(String fileName) {
    final directoryPath = _directoryPath;
    if (directoryPath == null) return null;
    return p.join(directoryPath, fileName);
  }

  Future<void> resolveDirectory() => _directory();

  Future<Directory> _directory() => _directoryFuture ??= _createDirectory();

  Future<Directory> _createDirectory() async {
    try {
      final documents = await getApplicationDocumentsDirectory();
      final directory = await Directory(p.join(documents.path, folderName))
          .create(recursive: true);
      _directoryPath = directory.path;
      return directory;
    } catch (_) {
      // Reset so the next call can retry.
      _directoryFuture = null;
      rethrow;
    }
  }
}
