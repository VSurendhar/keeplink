import 'package:keep_links/common/models/link_sort_option.dart';
import 'package:keep_links/core/data/database/entity/tag.dart';
import 'package:keep_links/core/data/database/entity/url.dart';
import 'package:keep_links/core/data/database/entity/url_tag.dart';

typedef FilteredLinks = ({
  List<Url> visibleUrls,
  List<Tag> chipTags,
  int? selectedTagId,
});

abstract final class LinkFilters {
  static FilteredLinks filterByTagAndSearch({
    required List<Url> urls,
    required List<Tag> tags,
    required List<UrlTag> urlTags,
    required int? selectedTagId,
    required String searchQuery,
    LinkSortOption sortOption = LinkSortOption.lastUpdatedNewest,
  }) {
    // Search runs before the chips are built, so a chip never leads to an empty
    // list.
    final searchMatchingUrls = _filterBySearch(urls, searchQuery);

    final urlIds = searchMatchingUrls.map((url) => url.id).nonNulls.toSet();
    final eligibleUrlTags = urlTags
        .where((urlTag) => urlIds.contains(urlTag.urlId))
        .toList();

    final eligibleTagIds = eligibleUrlTags
        .map((urlTag) => urlTag.tagId)
        .toSet();
    final eligibleTags = tags
        .where((tag) => eligibleTagIds.contains(tag.id))
        .toList();

    // Falls back to "All Items" when the selected chip is gone, so the list
    // isn't stuck on an invisible filter.
    final hasSelectedTag = eligibleTags.any((tag) => tag.id == selectedTagId);
    final activeTagId = hasSelectedTag ? selectedTagId : null;

    final filteredUrls = _filterByTag(
      searchMatchingUrls,
      eligibleUrlTags,
      tagId: activeTagId,
    );

    return (
      visibleUrls: sortUrls(filteredUrls, sortOption),
      chipTags: eligibleTags,
      selectedTagId: activeTagId,
    );
  }

  static List<Url> sortUrls(List<Url> urls, LinkSortOption sortOption) {
    final sorted = List<Url>.of(urls);
    sorted.sort((a, b) => _compareUrls(a, b, sortOption));
    return sorted;
  }

  static int _compareUrls(Url a, Url b, LinkSortOption sortOption) {
    switch (sortOption) {
      case LinkSortOption.lastUpdatedNewest:
        final byUpdatedAt = b.updatedAt.compareTo(a.updatedAt);
        if (byUpdatedAt != 0) return byUpdatedAt;
        return (b.id ?? 0).compareTo(a.id ?? 0);
      case LinkSortOption.lastUpdatedOldest:
        final byUpdatedAt = a.updatedAt.compareTo(b.updatedAt);
        if (byUpdatedAt != 0) return byUpdatedAt;
        return (a.id ?? 0).compareTo(b.id ?? 0);
      case LinkSortOption.createdNewest:
        final byCreatedAt = b.createdAt.compareTo(a.createdAt);
        if (byCreatedAt != 0) return byCreatedAt;
        return (b.id ?? 0).compareTo(a.id ?? 0);
      case LinkSortOption.titleAscending:
        final byLowerTitle = a.title.toLowerCase().compareTo(
          b.title.toLowerCase(),
        );
        if (byLowerTitle != 0) return byLowerTitle;
        final byExactTitle = a.title.compareTo(b.title);
        if (byExactTitle != 0) return byExactTitle;
        return (b.id ?? 0).compareTo(a.id ?? 0);
      case LinkSortOption.titleDescending:
        final byLowerTitle = b.title.toLowerCase().compareTo(
          a.title.toLowerCase(),
        );
        if (byLowerTitle != 0) return byLowerTitle;
        final byExactTitle = b.title.compareTo(a.title);
        if (byExactTitle != 0) return byExactTitle;
        return (b.id ?? 0).compareTo(a.id ?? 0);
    }
  }

  static bool matchesSearch(Url url, String searchQuery) {
    final searchText = searchQuery.trim().toLowerCase();
    if (searchText.isEmpty) return true;
    return url.title.toLowerCase().contains(searchText) ||
        url.url.toLowerCase().contains(searchText);
  }

  static List<Url> _filterBySearch(List<Url> urls, String searchQuery) {
    if (searchQuery.trim().isEmpty) return urls;
    return urls.where((url) => matchesSearch(url, searchQuery)).toList();
  }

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
