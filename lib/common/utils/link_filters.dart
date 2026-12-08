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
    // Ignore the tags of links that are not on this screen.
    final urlIds = urls.map((url) => url.id).nonNulls.toSet();
    final eligibleUrlTags = urlTags
        .where((urlTag) => urlIds.contains(urlTag.urlId))
        .toList();

    // Show a chip only for a tag that a link on this screen has.
    final eligibleTagsIds = eligibleUrlTags
        .map((urlTag) => urlTag.tagId)
        .toSet();
    final eligibleTags = tags
        .where((tag) => eligibleTagsIds.contains(tag.id))
        .toList();

    // If the selected chip is gone, go back to "All Items" (null).
    final hasSelectedTag = eligibleTags.any((tag) => tag.id == selectedTagId);
    // activeTagId has the tagId of the selected tag or the All Items (null)
    final activeTagId = hasSelectedTag ? selectedTagId : null;

    return (
      visibleUrls: _findMatchingUrls(
        urls,
        eligibleUrlTags,
        tagId: activeTagId,
        searchQuery: searchQuery,
      ),
      chipTags: eligibleTags,
      selectedTagId: activeTagId,
    );
  }

  /// Returns the links that have the tag [tagId] and match [searchQuery].
  ///
  /// A `null` [tagId] allows any tag. The search checks the title and the URL,
  /// ignoring case.
  static List<Url> _findMatchingUrls(
    List<Url> urls,
    List<UrlTag> urlTags, {
    required int? tagId,
    required String searchQuery,
  }) {
    final urlIdsWithTag = tagId == null
        ? null
        : urlTags
              .where((urlTag) => urlTag.tagId == tagId)
              .map((urlTag) => urlTag.urlId)
              .toSet();
    final searchText = searchQuery.trim().toLowerCase();

    return urls.where((url) {
      if (urlIdsWithTag != null && !urlIdsWithTag.contains(url.id)) {
        return false;
      }
      if (searchText.isEmpty) return true;
      return url.title.toLowerCase().contains(searchText) ||
          url.url.toLowerCase().contains(searchText);
    }).toList();
  }
}
