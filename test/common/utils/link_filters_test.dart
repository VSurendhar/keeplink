import 'package:flutter_test/flutter_test.dart';
import 'package:keep_links/common/models/link_sort_option.dart';
import 'package:keep_links/common/utils/link_filters.dart';
import 'package:keep_links/core/data/database/entity/tag.dart';
import 'package:keep_links/core/data/database/entity/url.dart';
import 'package:keep_links/core/data/database/entity/url_tag.dart';

void main() {
  Url makeUrl({
    required int id,
    required String title,
    required String url,
    int createdAt = 1000,
    int updatedAt = 1000,
  }) {
    return Url(
      id: id,
      url: url,
      title: title,
      metaImageUrl: '',
      metaDescription: '',
      folderId: 1,
      createdAt: createdAt,
      updatedAt: updatedAt,
      isFavorite: false,
    );
  }

  final flutterUrl = makeUrl(
    id: 1,
    title: 'Flutter Docs',
    url: 'https://flutter.dev',
    createdAt: 1000,
    updatedAt: 3000,
  );
  final dartUrl = makeUrl(
    id: 2,
    title: 'Dart Guide',
    url: 'https://dart.dev',
    createdAt: 3000,
    updatedAt: 2000,
  );
  final pastaUrl = makeUrl(
    id: 3,
    title: 'Pasta Recipe',
    url: 'https://food.example/pasta',
    createdAt: 2000,
    updatedAt: 1000,
  );

  final flutterTag = Tag(id: 10, tagName: 'Flutter');
  final mobileTag = Tag(id: 11, tagName: 'Mobile');
  final dartTag = Tag(id: 12, tagName: 'Dart');
  final foodTag = Tag(id: 13, tagName: 'Food');
  final unusedTag = Tag(id: 14, tagName: 'Unused');

  final urls = [flutterUrl, dartUrl, pastaUrl];
  final tags = [flutterTag, mobileTag, dartTag, foodTag, unusedTag];
  final urlTags = [
    UrlTag(urlId: 1, tagId: 10),
    UrlTag(urlId: 1, tagId: 11),
    UrlTag(urlId: 2, tagId: 12),
    UrlTag(urlId: 3, tagId: 13),
    // Row for a link not in `urls` (e.g. trashed or in another folder).
    UrlTag(urlId: 99, tagId: 14),
  ];

  group('LinkFilters.filterByTagAndSearch', () {
    test(
      'shows only tags used by links on the screen when search is empty',
      () {
        final result = LinkFilters.filterByTagAndSearch(
          urls: urls,
          tags: tags,
          urlTags: urlTags,
          selectedTagId: null,
          searchQuery: '',
        );

        expect(result.visibleUrls, urls);
        expect(result.chipTags, [flutterTag, mobileTag, dartTag, foodTag]);
        expect(result.selectedTagId, isNull);
      },
    );

    test('hides tags with no links matching the search query', () {
      final result = LinkFilters.filterByTagAndSearch(
        urls: urls,
        tags: tags,
        urlTags: urlTags,
        selectedTagId: null,
        searchQuery: 'flutter',
      );

      expect(result.visibleUrls, [flutterUrl]);
      expect(result.chipTags, [flutterTag, mobileTag]);
      expect(result.selectedTagId, isNull);
    });

    test('shows no tag chips when search matches no links', () {
      final result = LinkFilters.filterByTagAndSearch(
        urls: urls,
        tags: tags,
        urlTags: urlTags,
        selectedTagId: null,
        searchQuery: 'nonexistent',
      );

      expect(result.visibleUrls, isEmpty);
      expect(result.chipTags, isEmpty);
      expect(result.selectedTagId, isNull);
    });

    test('keeps selected tag when matching search results have it', () {
      final result = LinkFilters.filterByTagAndSearch(
        urls: urls,
        tags: tags,
        urlTags: urlTags,
        selectedTagId: mobileTag.id,
        searchQuery: 'flutter',
      );

      expect(result.visibleUrls, [flutterUrl]);
      expect(result.chipTags, [flutterTag, mobileTag]);
      expect(result.selectedTagId, mobileTag.id);
    });

    test('resets selected tag to null when search removes all its links', () {
      final result = LinkFilters.filterByTagAndSearch(
        urls: urls,
        tags: tags,
        urlTags: urlTags,
        selectedTagId: dartTag.id,
        searchQuery: 'flutter',
      );

      expect(result.visibleUrls, [flutterUrl]);
      expect(result.chipTags, [flutterTag, mobileTag]);
      expect(result.selectedTagId, isNull);
    });

    test('sorts matching links by all LinkSortOption values', () {
      final newestUpdated = LinkFilters.filterByTagAndSearch(
        urls: urls,
        tags: tags,
        urlTags: urlTags,
        selectedTagId: null,
        searchQuery: '',
        sortOption: LinkSortOption.lastUpdatedNewest,
      );
      expect(newestUpdated.visibleUrls, [flutterUrl, dartUrl, pastaUrl]);

      final oldestUpdated = LinkFilters.filterByTagAndSearch(
        urls: urls,
        tags: tags,
        urlTags: urlTags,
        selectedTagId: null,
        searchQuery: '',
        sortOption: LinkSortOption.lastUpdatedOldest,
      );
      expect(oldestUpdated.visibleUrls, [pastaUrl, dartUrl, flutterUrl]);

      final newestCreated = LinkFilters.filterByTagAndSearch(
        urls: urls,
        tags: tags,
        urlTags: urlTags,
        selectedTagId: null,
        searchQuery: '',
        sortOption: LinkSortOption.createdNewest,
      );
      expect(newestCreated.visibleUrls, [dartUrl, pastaUrl, flutterUrl]);

      final titleAsc = LinkFilters.filterByTagAndSearch(
        urls: urls,
        tags: tags,
        urlTags: urlTags,
        selectedTagId: null,
        searchQuery: '',
        sortOption: LinkSortOption.titleAscending,
      );
      expect(titleAsc.visibleUrls, [dartUrl, flutterUrl, pastaUrl]);

      final titleDesc = LinkFilters.filterByTagAndSearch(
        urls: urls,
        tags: tags,
        urlTags: urlTags,
        selectedTagId: null,
        searchQuery: '',
        sortOption: LinkSortOption.titleDescending,
      );
      expect(titleDesc.visibleUrls, [pastaUrl, flutterUrl, dartUrl]);
    });

    test(
      'preserves selected sort order when searching and filtering by tag',
      () {
        final result = LinkFilters.filterByTagAndSearch(
          urls: urls,
          tags: tags,
          urlTags: urlTags,
          selectedTagId: null,
          searchQuery: 'https://',
          sortOption: LinkSortOption.titleAscending,
        );

        expect(result.visibleUrls, [dartUrl, flutterUrl, pastaUrl]);
      },
    );
  });
}
