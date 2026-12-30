import 'package:injectable/injectable.dart';
import 'package:keep_links/core/data/database/database_url_store.dart';
import 'package:keep_links/core/data/database/entity/folder.dart';
import 'package:keep_links/core/data/database/entity/tag.dart';
import 'package:keep_links/core/data/database/entity/url.dart';
import 'package:keep_links/core/data/database/entity/url_tag.dart';
import 'package:keep_links/core/data/database/models/database_snapshot.dart';

export 'package:keep_links/core/data/database/database_url_store.dart';
export 'package:keep_links/core/data/database/mock_url_store.dart';
export 'package:keep_links/core/data/database/models/database_snapshot.dart';
export 'package:keep_links/core/data/database/url_store_switcher.dart';

@lazySingleton
abstract class UrlStore {
  @factoryMethod
  factory UrlStore() => DatabaseUrlStore();

  /// Revives a trashed folder with the same name instead of inserting, because
  /// folder names are unique.
  Future<int> insertFolder(Folder folder);

  /// Revives a trashed tag with the same name instead of inserting, because tag
  /// names are unique.
  Future<int> insertTag(Tag tag);

  Future<Folder?> findFolderForUrlId(int id);

  Stream<List<Folder>> findAllFolders();

  Stream<List<Url>> findAllUrl();

  Stream<List<Url>> findTrashedUrls();

  Future<List<Folder>> findFoldersOfTrashedUrls();

  Future<List<Tag>> findTagsOfTrashedUrls();

  Future<List<UrlTag>> findUrlTagsOfTrashedUrls();

  Stream<List<Tag>> findAllTags();

  Stream<List<UrlTag>> findAllUrlTags();

  Future<Folder?> findFolderById(int id);

  /// Case-sensitive: names can be in any language, where case folding doesn't
  /// apply or behaves inconsistently.
  Future<Folder?> findFolderByName(String folderName);

  /// Also returns trashed URLs, so callers must check [Url.trash].
  Future<Url?> findUrlById(int id);

  Future<Url?> findUrlByUrlString(String url);

  /// Case-sensitive, for the same reason as [findFolderByName].
  Future<Url?> findUrlByTitle(String title);

  Future<Tag?> findTagById(int id);

  /// Case-sensitive, for the same reason as [findFolderByName].
  Future<Tag?> findTagByName(String tagName);

  Future<UrlTag?> findUrlTag(int urlId, int tagId);

  Future<List<Tag>> findTagsForUrlId(int urlId);

  Future<Map<int, int>> findUrlCountPerFolder();

  Future<Map<int, int>> findUrlCountPerTag();

  /// Also deletes the defaults; seed them again afterwards.
  Future<void> clearAll();

  /// The only way to save a URL. Never creates folders or tags, and checks
  /// everything before inserting, so a failure saves nothing.
  Future<int> createUrl({required Url url, List<int> tagIds = const []});

  /// The old preview image isn't deleted here; the startup sweep removes it.
  Future<void> updateUrl({required Url url, List<int> tagIds = const []});

  Future<void> moveUrlToTrash(int urlId);

  Future<void> restoreUrl(int urlId);

  /// The preview image isn't deleted here; the startup sweep removes it.
  Future<void> deleteTrashedUrl(int urlId);

  Future<void> emptyTrash();

  /// A folder that trashed URLs still use is marked trashed instead of deleted,
  /// so they can be restored into it.
  Future<void> deleteFolderAndMoveUrls({
    required int sourceFolderId,
    required int targetFolderId,
  });

  /// A tag that trashed URLs still use is marked trashed instead of deleted, so
  /// they can be restored with it.
  Future<void> deleteTagAndUrlTags(int tagId);

  Future<void> seedDefaultFolderIfNotExist();

  Future<void> seedDefaultTagsIfNotExist();

  Future<DatabaseSnapshot> readSnapshot();

  /// The snapshot's ids only tie its entries together; new ids are given.
  /// Folders and tags with the same name are reused.
  Future<void> importSnapshot(DatabaseSnapshot snapshot);

  static Map<int, int> countById(Iterable<int> ids) {
    final counts = <int, int>{};
    for (final id in ids) {
      counts[id] = (counts[id] ?? 0) + 1;
    }
    return counts;
  }
}
