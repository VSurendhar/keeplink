import 'package:keep_links/core/data/database/entity/tag.dart';
import 'package:keep_links/core/data/database/entity/url.dart';
import 'package:keep_links/core/data/database/entity/url_tag.dart';

/// What a links screen should show.
///
/// - `visibleUrls`: the links to show.
/// - `chipTags`: the tags to show as chips.
/// - `selectedTagId`: the highlighted chip, `null` for "All Items".
typedef FilteredLinks = ({
  List<Url> visibleUrls,
  List<Tag> chipTags,
  int? selectedTagId,
});

/// Filters links by tag and search text.
abstract final class LinkFilters {
  /// Returns the links and tag chips to show on a screen.
  ///
  /// - [urls]: all links that belong to the screen.
  /// - [tags]: all saved tags.
  /// - [urlTags]: which link has which tag, for all links.
  /// - [selectedTagId]: the chip the user tapped, `null` for "All Items".
  /// - [searchQuery]: the text in the search bar.
  static FilteredLinks filterByTagAndSearch({
    required List<Url> urls,
    required List<Tag> tags,
    required List<UrlTag> urlTags,
    required int? selectedTagId,
    required String searchQuery,
  }) {
    // Filter by search first so tag chips only include tags that belong to
    // at least one link matching the current search on this screen.
    final searchMatchingUrls = _filterBySearch(urls, searchQuery);

    // Ignore the tags of links that are not on this screen or don't match
    // the search.
    final urlIds = searchMatchingUrls.map((url) => url.id).nonNulls.toSet();
    final eligibleUrlTags = urlTags
        .where((urlTag) => urlIds.contains(urlTag.urlId))
        .toList();

    // Show a chip only for a tag that a matching link on this screen has.
    final eligibleTagIds = eligibleUrlTags
        .map((urlTag) => urlTag.tagId)
        .toSet();
    final eligibleTags = tags
        .where((tag) => eligibleTagIds.contains(tag.id))
        .toList();

    // If the selected chip is gone, go back to "All Items" (null).
    final hasSelectedTag = eligibleTags.any((tag) => tag.id == selectedTagId);
    // activeTagId has the tagId of the selected tag or the All Items (null)
    final activeTagId = hasSelectedTag ? selectedTagId : null;

    return (
      visibleUrls: _filterByTag(
        searchMatchingUrls,
        eligibleUrlTags,
        tagId: activeTagId,
      ),
      chipTags: eligibleTags,
      selectedTagId: activeTagId,
    );
  }

  /// Whether [url] matches [searchQuery] by title or URL, ignoring case.
  static bool matchesSearch(Url url, String searchQuery) {
    final searchText = searchQuery.trim().toLowerCase();
    if (searchText.isEmpty) return true;
    return url.title.toLowerCase().contains(searchText) ||
        url.url.toLowerCase().contains(searchText);
  }

  /// Returns the links in [urls] that match [searchQuery] by title or URL,
  /// ignoring case.
  static List<Url> _filterBySearch(List<Url> urls, String searchQuery) {
    if (searchQuery.trim().isEmpty) return urls;
    return urls.where((url) => matchesSearch(url, searchQuery)).toList();
  }

  /// Returns the links in [urls] that have [tagId], or all of [urls] when
  /// [tagId] is `null`.
  static List<Url> _filterByTag(
    List<Url> urls,
    List<UrlTag> urlTags, {
    required int? tagId,
  }) {
    if (tagId == null) return urls;

    final urlIdsWithTag = urlTags
        .where((urlTag) => urlTag.tagId == tagId)
        .map((urlTag) => urlTag.urlId)
        .toSet();

    return urls.where((url) => urlIdsWithTag.contains(url.id)).toList();
  }
}
