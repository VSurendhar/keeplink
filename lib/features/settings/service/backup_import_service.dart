import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:injectable/injectable.dart';
import 'package:keep_links/core/data/database/entity/folder.dart';
import 'package:keep_links/core/data/database/entity/tag.dart';
import 'package:keep_links/core/data/database/entity/url.dart';
import 'package:keep_links/core/data/database/entity/url_tag.dart';
import 'package:keep_links/core/data/database/url_store.dart';
import 'package:keep_links/core/data/files/delete_temporary_file.dart';
import 'package:keep_links/core/data/files/preview_image_storage.dart';
import 'package:keep_links/features/logger/logger.dart';
import 'package:keep_links/features/settings/service/backup_archive.dart';

/// Imports a backup ZIP, all of it or nothing.
///
/// Errors are thrown to the business layer. The only ones caught here are for
/// deleting the copied images again.
@lazySingleton
class BackupImportService {
  BackupImportService(this._previewImageStorage);

  final PreviewImageStorage _previewImageStorage;

  /// Imports the backup file at [path] into [urlStore].
  ///
  /// [path] is a temporary copy, which is deleted whether or not the import
  /// succeeds.
  Future<void> import(UrlStore urlStore, String path) async {
    try {
      await _importFile(urlStore, path);
    } finally {
      await deleteTemporaryFile(File(path));
    }
  }

  /// The whole file is checked before anything is written.
  Future<void> _importFile(UrlStore urlStore, String path) async {
    final archive = await _decode(await File(path).readAsBytes());

    // Name in the backup to the name it was stored under.
    final storedNames = <String, String>{};
    try {
      for (final MapEntry(:key, :value) in archive.images.entries) {
        storedNames[key] = await _previewImageStorage.storeAs(key, value);
      }
      await urlStore.importSnapshot(_toSnapshot(archive, storedNames));
    } catch (_) {
      await _deleteImages(storedNames.values);
      rethrow;
    }
  }

  /// Static, so the isolate is only sent [bytes].
  static Future<BackupArchive> _decode(Uint8List bytes) =>
      Isolate.run(() => BackupArchive.decode(bytes));

  /// Uses the backup's counter ids; the store assigns the real ones.
  DatabaseSnapshot _toSnapshot(
    BackupArchive archive,
    Map<String, String> storedNames,
  ) {
    final data = archive.data;
    final urls = <Url>[];
    final urlTags = <UrlTag>[];
    for (final link in data.links) {
      // Only ties the tag links to their URL.
      final urlId = urls.length + 1;
      urls.add(
        Url(
          id: urlId,
          url: link.url,
          title: link.title,
          metaImageUrl: link.metaImageUrl,
          metaDescription: link.metaDescription,
          folderId: link.folderId,
          createdAt: link.createdAt,
          updatedAt: link.updatedAt,
          previewImageName: storedNames[link.previewImageName],
          trash: link.trash,
        ),
      );
      urlTags.addAll(
        link.tagIds.map((tagId) => UrlTag(urlId: urlId, tagId: tagId)),
      );
    }

    return DatabaseSnapshot(
      folders: [
        for (final folder in data.folders)
          Folder(id: folder.id, folderName: folder.name, trash: folder.trash),
      ],
      tags: [
        for (final tag in data.tags)
          Tag(id: tag.id, tagName: tag.name, trash: tag.trash),
      ],
      urls: urls,
      urlTags: urlTags,
    );
  }

  /// Failures are only logged, so the import's own error isn't replaced. The
  /// startup sweep removes what is left.
  Future<void> _deleteImages(Iterable<String> fileNames) async {
    for (final fileName in fileNames) {
      try {
        await _previewImageStorage.delete(fileName);
      } catch (e, st) {
        logError('Failed to delete image $fileName', e, stackTrace: st);
      }
    }
  }
}
