import 'package:keep_links/core/data/database/entity/folder.dart';
import 'package:keep_links/core/data/database/entity/tag.dart';
import 'package:keep_links/core/data/database/entity/url.dart';
import 'package:keep_links/core/data/database/entity/url_tag.dart';

/// All folders, tags, URLs and URL-tag links, saved and trashed. Used to export
/// and import them together.
class DatabaseSnapshot {
  const DatabaseSnapshot({
    required this.folders,
    required this.tags,
    required this.urls,
    required this.urlTags,
  });

  final List<Folder> folders;
  final List<Tag> tags;
  final List<Url> urls;
  final List<UrlTag> urlTags;

  @override
  String toString() {
    return 'DatabaseSnapshot{folders: $folders, tags: $tags, urls: $urls, urlTags: $urlTags}';
  }
}
