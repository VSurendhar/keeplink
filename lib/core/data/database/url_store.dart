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

  // Insert Operations

  /// Inserts [folder] as it is and returns its id.
  ///
  /// If a trashed folder has the same name, it is made visible again
  /// (`trash = false`) and its id returned; [folder] isn't inserted.
  ///
  /// Folder names are unique: if the name or `id` is already taken, the
  /// database store throws (unique constraint) and the mock store throws a
  /// [StateError]. Callers should check first (e.g. with [findFolderByName])
  /// to show a friendly message.
  Future<int> insertFolder(Folder folder);

  /// Inserts [tag] as it is and returns its id.
  ///
  /// If a trashed tag has the same name, it is made visible again
  /// (`trash = false`) and its id returned; [tag] isn't inserted.
  ///
  /// Tag names are unique: if the name or `id` is already taken, the
  /// database store throws (unique constraint) and the mock store throws a
  /// [StateError]. Callers should check first (e.g. with [findTagByName]) to
  /// show a friendly message.
  Future<int> insertTag(Tag tag);

  // Query Operations

  /// Returns the folder of the URL with this [id].
  ///
  /// Returns `null` if the URL doesn't exist or its folder no longer exists.
  Future<Folder?> findFolderForUrlId(int id);

  /// Emits all folders that are not trashed, now and again whenever the folder
  /// table changes.
  Stream<List<Folder>> findAllFolders();

  /// Emits all URLs that are not in the trash, now and again whenever the URL
  /// table changes.
  ///
  /// The most recently changed URL comes first (`updatedAt`, newest first,
  /// then the highest id).
  Stream<List<Url>> findAllUrl();

  /// Emits all trashed URLs, now and again whenever the URL table changes.
  ///
  /// The most recently trashed URL comes first (`updatedAt`, newest first).
  Stream<List<Url>> findTrashedUrls();

  /// Returns the folders of trashed URLs, including trashed folders.
  Future<List<Folder>> findFoldersOfTrashedUrls();

  /// Returns the tags of trashed URLs, including trashed tags.
  Future<List<Tag>> findTagsOfTrashedUrls();

  /// Returns the URL-tag links of trashed URLs.
  Future<List<UrlTag>> findUrlTagsOfTrashedUrls();

  /// Emits all tags that are not trashed, now and again whenever the tag table
  /// changes.
  Stream<List<Tag>> findAllTags();

  /// Emits all URL-tag links now and again whenever they change.
  Stream<List<UrlTag>> findAllUrlTags();

  /// Returns the folder with this [id], or `null` if there is none.
  ///
  /// Also returns trashed folders.
  Future<Folder?> findFolderById(int id);

  /// Returns the folder named exactly [folderName], or `null` if there is
  /// none. Trashed folders are ignored.
  ///
  /// Case-sensitive: folder names can be in any language, where case folding
  /// doesn't apply or behaves inconsistently.
  Future<Folder?> findFolderByName(String folderName);

  /// Returns the URL with this [id], or `null` if there is none.
  ///
  /// Also returns trashed URLs: a screen that opens or edits a URL must check
  /// [Url.trash].
  Future<Url?> findUrlById(int id);

  /// Returns the saved URL whose address is exactly [url], or `null` if there
  /// is none. Trashed URLs are ignored. Used for the duplicate check.
  Future<Url?> findUrlByUrlString(String url);

  /// Returns the saved URL whose title is exactly [title], or `null` if there
  /// is none. Trashed URLs are ignored. Used for the duplicate check.
  ///
  /// Case-sensitive, for the same reason as [findFolderByName].
  Future<Url?> findUrlByTitle(String title);

  /// Returns the tag with this [id], or `null` if there is none.
  ///
  /// Also returns trashed tags.
  Future<Tag?> findTagById(int id);

  /// Returns the tag named exactly [tagName], or `null` if there is none.
  /// Trashed tags are ignored.
  ///
  /// Case-sensitive, for the same reason as [findFolderByName].
  Future<Tag?> findTagByName(String tagName);

  /// Returns the link between [urlId] and [tagId], or `null` if they aren't
  /// linked.
  Future<UrlTag?> findUrlTag(int urlId, int tagId);

  /// Returns the tags of the URL [urlId], or an empty list if it has none.
  Future<List<Tag>> findTagsForUrlId(int urlId);

  /// Number of saved URLs in each folder, keyed by folder id. Trashed URLs
  /// aren't counted.
  ///
  /// Folders with no saved URLs are not in the map; read them as `counts[id] ?? 0`.
  Future<Map<int, int>> findUrlCountPerFolder();

  /// Number of saved URLs with each tag, keyed by tag id. Trashed URLs aren't
  /// counted.
  ///
  /// Tags with no saved URLs are not in the map; read them as `counts[id] ?? 0`.
  Future<Map<int, int>> findUrlCountPerTag();

  /// Deletes all URL-tag links, URLs, tags and folders. Returns nothing.
  ///
  /// The database store runs it in one transaction, so on failure nothing is
  /// deleted.
  ///
  /// The default folder and tags are deleted too; call
  /// [seedDefaultFolderIfNotExist] and [seedDefaultTagsIfNotExist] afterwards
  /// to restore them.
  Future<void> clearAll();

  /// Saves [url] in its folder (`url.folderId`) and links it to [tagIds].
  /// Returns the new URL's id.
  ///
  /// The only way to save a URL. Never creates folders or tags: they must
  /// already exist (the selection sheets create them). Everything is checked
  /// before anything is inserted, so on any failure nothing is saved. The
  /// database store also runs it in one transaction, and as a last resort its
  /// unique constraints reject a duplicate address or title, and its foreign
  /// keys reject a missing folder or tag.
  ///
  /// Special cases:
  /// - **Duplicate URL**: throws `DuplicateUrlException` if a saved URL
  ///   has the same address, or any URL has the same `id` (when [url] has one).
  /// - **Duplicate title**: throws `DuplicateTitleException` if a saved
  ///   URL has the same title.
  /// - **Trashed URL**: if [url] is trashed, its address and title aren't
  ///   checked, since they can repeat in the trash. Its folder and tags may be
  ///   trashed too.
  /// - **Missing folder**: throws `FolderNotFoundException` if no folder has
  ///   `url.folderId`, or if that folder is trashed.
  /// - **Missing tag**: throws `TagNotFoundException` for the first id in
  ///   [tagIds] that has no tag, or whose tag is trashed.
  /// - **Repeated tag id**: an id listed twice in [tagIds] is linked once.
  Future<int> createUrl({required Url url, List<int> tagIds = const []});

  /// Saves the changes to the saved URL `url.id`: its address, title, meta
  /// fields, folder and preview image come from [url], and its tags are
  /// replaced by [tagIds]. Returns nothing.
  ///
  /// `updatedAt` is set to the current time. `createdAt` and
  /// `trash` are kept from the saved URL. Like [createUrl], it never creates
  /// folders or tags, and everything is checked before anything changes; the
  /// database store also runs it in one transaction. URL and URL-tag streams
  /// are notified.
  ///
  /// The old preview image isn't deleted when [url] has a new one; the startup
  /// sweep removes it.
  ///
  /// Special cases:
  /// - **Missing URL**: throws `UrlNotFoundException` if `url.id` is `null`,
  ///   or no saved URL has it.
  /// - **Duplicate URL**: throws `DuplicateUrlException` if another saved URL
  ///   has the same address. The URL itself doesn't count.
  /// - **Duplicate title**: throws `DuplicateTitleException` if another saved
  ///   URL has the same title.
  /// - **Missing folder or tag**: throws `FolderNotFoundException` or
  ///   `TagNotFoundException` if the folder or a tag doesn't exist or is
  ///   trashed.
  /// - **Repeated tag id**: an id listed twice in [tagIds] is linked once.
  Future<void> updateUrl({required Url url, List<int> tagIds = const []});

  /// Moves the saved URL [urlId] to the trash. Returns nothing.
  ///
  /// Its `updatedAt` is set to the current time. It keeps its folder and tags,
  /// which aren't touched, and its preview image. URL streams are notified.
  ///
  /// Special cases:
  /// - **Missing URL**: throws `UrlNotFoundException` if no saved URL has
  ///   [urlId].
  Future<void> moveUrlToTrash(int urlId);

  /// Restores the trashed URL [urlId] with its original folder and tags.
  /// Returns nothing.
  ///
  /// The URL becomes saved again, and `updatedAt` is set to the current time.
  /// If its folder or any of its tags are trashed, they become visible again.
  /// Everything is checked before anything changes, and the database store runs
  /// it in one transaction, so on failure nothing is restored.
  ///
  /// Special cases:
  /// - **Missing URL**: throws `UrlNotFoundException` if no trashed URL has
  ///   [urlId].
  /// - **Duplicate URL**: throws `DuplicateUrlException` if a saved URL has the
  ///   same address. Checked before the title.
  /// - **Duplicate title**: throws `DuplicateTitleException` if a saved URL has
  ///   the same title.
  /// - **Missing folder or tag**: throws `FolderNotFoundException` or
  ///   `TagNotFoundException` if its folder or one of its tags no longer
  ///   exists.
  Future<void> restoreUrl(int urlId);

  /// Permanently deletes the trashed URL [urlId] and its URL-tag links, then its
  /// folder and tags if they are trashed and no other URL uses them. Returns
  /// nothing.
  ///
  /// Its preview image isn't deleted; the startup sweep removes it. The database
  /// store runs it in one transaction, so on failure nothing is deleted.
  ///
  /// Special cases:
  /// - **Missing URL**: throws `UrlNotFoundException` if no trashed URL has
  ///   [urlId]. A saved URL is never deleted.
  Future<void> deleteTrashedUrl(int urlId);

  /// Permanently deletes all trashed URLs and their URL-tag links, then the
  /// trashed folders and tags that no URL uses. Returns nothing.
  ///
  /// Saved URLs, and folders and tags that aren't trashed, aren't touched.
  /// Preview images aren't deleted either; the startup sweep removes them. The
  /// database store runs it in one transaction, so on failure nothing is
  /// deleted.
  ///
  /// Special cases:
  /// - **Empty trash**: nothing to delete; it does nothing.
  Future<void> emptyTrash();

  /// Deletes the folder [sourceFolderId] and moves its saved URLs into the
  /// folder [targetFolderId]. Returns nothing.
  ///
  /// Moved URLs have their `updatedAt` set to the current time. Trashed URLs
  /// aren't touched. If the folder has any, it is marked as trashed
  /// (`Folder.trash`) instead of deleted, so they can be restored into it.
  ///
  /// Checks run before anything changes, and the database store runs it in
  /// one transaction, so on failure nothing is moved or deleted. Folder and
  /// URL streams are notified.
  ///
  /// Special cases:
  /// - **Same folder**: throws `ArgumentError` if both ids are equal.
  /// - **Missing folder**: throws `FolderNotFoundException` if either folder
  ///   doesn't exist, or if the target folder is trashed.
  /// - **Default folder**: throws `ArgumentError` if [sourceFolderId] is a
  ///   default folder (`AppDefaults.isDefaultFolder`).
  /// - **Empty folder**: no URLs to move; the folder is just deleted.
  Future<void> deleteFolderAndMoveUrls({
    required int sourceFolderId,
    required int targetFolderId,
  });

  /// Deletes the tag [tagId] and its URL-tag links to saved URLs. Returns
  /// nothing.
  ///
  /// The tag links of trashed URLs aren't touched. If there are any, the tag is
  /// marked as trashed (`Tag.trash`) instead of deleted, so the URLs can be
  /// restored with it.
  ///
  /// URLs are never changed or deleted: each linked URL keeps its other
  /// tags, and a URL whose only tag was [tagId] is left with no tags. No
  /// other tag is linked in its place. The database store runs it in one
  /// transaction, so on failure nothing is deleted. Tag and URL-tag streams
  /// are notified.
  ///
  /// Special cases:
  /// - **Missing tag**: throws `TagNotFoundException` if no tag has [tagId].
  /// - **Default tag**: throws `ArgumentError` if [tagId] is a default tag
  ///   (`AppDefaults.isDefaultTag`).
  /// - **Unused tag**: no links to delete; the tag is just deleted.
  Future<void> deleteTagAndUrlTags(int tagId);

  /// Inserts each folder in `AppDefaults.defaultFolders` whose name
  /// (case-sensitive) doesn't exist yet. Returns nothing.
  ///
  /// Safe to call on every app start: existing folders are left unchanged.
  Future<void> seedDefaultFolderIfNotExist();

  /// Inserts each tag in `AppDefaults.defaultTags` whose name (case-sensitive)
  /// doesn't exist yet. Returns nothing.
  ///
  /// Safe to call on every app start: existing tags are left unchanged.
  Future<void> seedDefaultTagsIfNotExist();

  /// Returns all folders, tags, URLs and URL-tag links, saved and trashed. The
  /// database store reads them in one transaction.
  Future<DatabaseSnapshot> readSnapshot();

  /// Adds the folders, tags and URLs of [snapshot] to the store. Returns
  /// nothing.
  ///
  /// The ids in [snapshot] only tie its entries together; new ids are given.
  /// The database store runs it in one transaction, so on failure nothing is
  /// added.
  ///
  /// A folder or tag with the same name as an existing one, trashed or not,
  /// reuses it. It is made visible again if a saved URL of [snapshot] needs it.
  /// URLs are added like with [createUrl], trashed ones into the trash.
  ///
  /// Special cases:
  /// - **Duplicate URL or title**: throws `DuplicateUrlException` or
  ///   `DuplicateTitleException` for a saved URL of [snapshot], as
  ///   [createUrl] does.
  /// - **Missing folder or tag**: throws `FolderNotFoundException` or
  ///   `TagNotFoundException` if [snapshot] refers to one it doesn't have.
  Future<void> importSnapshot(DatabaseSnapshot snapshot);

  /// Counts how many times each id appears in [ids], e.g. `[1, 1, 4]` gives
  /// `{1: 2, 4: 1}`. Used for URL counts per folder and per tag.
  static Map<int, int> countById(Iterable<int> ids) {
    final counts = <int, int>{};
    for (final id in ids) {
      counts[id] = (counts[id] ?? 0) + 1;
    }
    return counts;
  }
}
