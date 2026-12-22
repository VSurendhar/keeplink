import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:keep_links/features/settings/exception/corrupted_backup_exception.dart';
import 'package:keep_links/features/settings/models/backup_data.dart';

class BackupArchive {
  const BackupArchive({required this.data, required this.images});

  /// Writes a backup file to [zipPath]. Images are streamed from [imagePaths],
  /// their paths by file name, one at a time.
  static Future<void> write(
    String zipPath,
    BackupData data,
    Map<String, String> imagePaths,
  ) async {
    final zip = ZipFileEncoder()..create(zipPath, level: ZipFileEncoder.gzip);
    try {
      zip.addArchiveFile(
        ArchiveFile.string(_jsonName, jsonEncode(data.toJson())),
      );
      for (final MapEntry(:key, :value) in imagePaths.entries) {
        await zip.addFile(File(value), '$_imageFolder$key');
      }
    } finally {
      await zip.close();
    }
  }

  /// Reads and checks a whole backup file.
  ///
  /// Throws [CorruptedBackupException] if [bytes] aren't a valid ZIP, a file in
  /// it can't be extracted, `backup.json` is missing or doesn't match the model,
  /// or a link refers to something that isn't in the backup.
  factory BackupArchive.decode(Uint8List bytes) {
    try {
      final files = <String, Uint8List>{};
      for (final file in ZipDecoder().decodeBytes(bytes, verify: true)) {
        if (!file.isFile) continue;
        final content = file.readBytes();
        if (content == null) {
          throw CorruptedBackupException('Cannot extract ${file.name}');
        }
        files[file.name] = content;
      }

      final json = files[_jsonName];
      if (json == null) {
        throw const CorruptedBackupException('backup.json is missing');
      }
      final data = BackupData.fromJson(
        jsonDecode(utf8.decode(json)) as Map<String, dynamic>,
      );

      final folderIds = data.folders.map((folder) => folder.id).toSet();
      final tagIds = data.tags.map((tag) => tag.id).toSet();
      final images = <String, Uint8List>{};
      for (final link in data.links) {
        if (!folderIds.contains(link.folderId) ||
            !tagIds.containsAll(link.tagIds)) {
          throw CorruptedBackupException('Missing folder or tag of $link');
        }
        final name = link.previewImageName;
        if (name == null || name.isEmpty) continue;
        final image = files['$_imageFolder$name'];
        if (!_isPlainFileName(name) || image == null) {
          throw CorruptedBackupException('Missing or unsafe image $name');
        }
        images[name] = image;
      }
      return BackupArchive(data: data, images: images);
    } on CorruptedBackupException {
      rethrow;
    } catch (e) {
      // The ZIP, UTF-8, JSON and model readers each fail in their own way.
      throw CorruptedBackupException('$e');
    }
  }

  static const _jsonName = 'backup.json';
  static const _imageFolder = 'images/';

  final BackupData data;

  /// Image content by file name.
  final Map<String, Uint8List> images;

  static bool _isPlainFileName(String name) =>
      name != '.' && name != '..' && !name.contains(RegExp(r'[/\\]'));

  @override
  String toString() {
    return 'BackupArchive{data: $data, images: ${images.keys.toList()}}';
  }
}
