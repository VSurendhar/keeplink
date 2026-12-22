import 'dart:io';
import 'dart:isolate';

import 'package:injectable/injectable.dart';
import 'package:keep_links/core/data/database/url_store.dart';
import 'package:keep_links/core/data/files/downloads_storage.dart';
import 'package:keep_links/core/data/files/preview_image_storage.dart';
import 'package:keep_links/features/logger/logger.dart';
import 'package:keep_links/features/settings/models/backup_data.dart';
import 'package:keep_links/features/settings/models/backup_folder.dart';
import 'package:keep_links/features/settings/models/backup_link.dart';
import 'package:keep_links/features/settings/models/backup_tag.dart';
import 'package:keep_links/features/settings/service/backup_archive.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Saves all data as a backup ZIP in the Downloads export folder.
///
/// Errors are not caught here: callers in the business layer handle them.
@lazySingleton
class BackupExportService {
  BackupExportService(this._previewImageStorage, this._downloadsStorage);

  final PreviewImageStorage _previewImageStorage;
  final DownloadsStorage _downloadsStorage;

  Future<void> export(UrlStore urlStore) async {
    final (data, imagePaths) = await _collect(await urlStore.readSnapshot());

    final fileName = _fileName(DateTime.now());
    final temporary = await getTemporaryDirectory();
    final zip = File(p.join(temporary.path, fileName));
    try {
      await _writeZip(zip.path, data, imagePaths);
      await _downloadsStorage.saveExport(fileName, zip.path);
    } finally {
      await _deleteTemporary(zip);
    }
  }

  /// Static, so the isolate is only sent the arguments.
  static Future<void> _writeZip(
    String zipPath,
    BackupData data,
    Map<String, String> imagePaths,
  ) => Isolate.run(() => BackupArchive.write(zipPath, data, imagePaths));

  /// Failures are only logged, so the export's own result isn't replaced.
  Future<void> _deleteTemporary(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } catch (e, st) {
      logError('Failed to delete ${file.path}', e, stackTrace: st);
    }
  }

  /// The backup's data, and the path of each image it uses by file name.
  Future<(BackupData, Map<String, String>)> _collect(
    DatabaseSnapshot snapshot,
  ) async {
    // Counter ids for the backup, by database id.
    final folderIds = <int?, int>{};
    final folders = <BackupFolder>[];
    for (final folder in snapshot.folders) {
      final id = folders.length + 1;
      folderIds[folder.id] = id;
      folders.add(
        BackupFolder(id: id, name: folder.folderName, trash: folder.trash),
      );
    }

    final tagIds = <int?, int>{};
    final tags = <BackupTag>[];
    for (final tag in snapshot.tags) {
      final id = tags.length + 1;
      tagIds[tag.id] = id;
      tags.add(BackupTag(id: id, name: tag.tagName, trash: tag.trash));
    }

    final tagIdsByUrlId = <int, List<int>>{};
    for (final urlTag in snapshot.urlTags) {
      final tagId = tagIds[urlTag.tagId];
      if (tagId != null) {
        tagIdsByUrlId.putIfAbsent(urlTag.urlId, () => []).add(tagId);
      }
    }

    final imagePaths = <String, String>{};
    final links = <BackupLink>[];
    for (final url in snapshot.urls) {
      final folderId = folderIds[url.folderId];
      if (folderId == null) {
        throw StateError('No folder for $url');
      }
      var imageName = url.previewImageName;
      if (imageName != null && !imagePaths.containsKey(imageName)) {
        final path = await _previewImageStorage.existingPath(imageName);
        if (path == null) {
          imageName = null;
        } else {
          imagePaths[imageName] = path;
        }
      }
      links.add(
        BackupLink(
          url: url.url,
          title: url.title,
          metaImageUrl: url.metaImageUrl,
          metaDescription: url.metaDescription,
          folderId: folderId,
          tagIds: tagIdsByUrlId[url.id] ?? const [],
          createdAt: url.createdAt,
          updatedAt: url.updatedAt,
          previewImageName: imageName,
          trash: url.trash,
        ),
      );
    }

    return (BackupData(folders: folders, tags: tags, links: links), imagePaths);
  }

  /// E.g. `keep_links_backup_20261222_153000.zip`.
  String _fileName(DateTime time) {
    String two(int value) => value.toString().padLeft(2, '0');
    return 'keep_links_backup_${time.year}${two(time.month)}${two(time.day)}_'
        '${two(time.hour)}${two(time.minute)}${two(time.second)}.zip';
  }
}
