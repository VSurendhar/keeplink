import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:keep_links/common/models/link_sort_option.dart';
import 'package:keep_links/common/models/link_view_mode.dart';
import 'package:keep_links/core/data/database/entity/tag.dart';
import 'package:keep_links/core/data/database/entity/url.dart';
import 'package:keep_links/core/data/database/mock_url_store.dart';
import 'package:keep_links/core/data/files/preview_image_storage.dart';
import 'package:keep_links/features/dashboard/bloc/dashboard_bloc.dart';
import 'package:keep_links/features/dashboard/bloc/dashboard_event.dart';
import 'package:keep_links/features/dashboard/bloc/dashboard_state.dart';
import 'package:keep_links/features/logger/logger.dart';

class _FakePreviewImageStorage extends PreviewImageStorage {
  @override
  Future<Directory> resolveDirectory() async => Directory.systemTemp;
}

void main() {
  setUpAll(initLogger);

  group('DashboardBloc sort', () {
    test(
      'sorts links and preserves sort order across search, tag filter, and view mode',
      () async {
        final store = MockUrlStore();
        final storeChanges = StreamController<void>.broadcast();
        addTearDown(storeChanges.close);

        final folder = await store.findFolderByName('Defaults');
        final folderId = folder!.id!;
        final devTagId = await store.insertTag(Tag(tagName: 'Dev'));

        await store.createUrl(
          url: Url(
            url: 'https://zebra.dev',
            title: 'Zebra Docs',
            metaImageUrl: '',
            metaDescription: '',
            folderId: folderId,
            createdAt: 1000,
            updatedAt: 3000,
            isFavorite: false,
          ),
          tagIds: [devTagId],
        );
        await store.createUrl(
          url: Url(
            url: 'https://alpha.dev',
            title: 'Alpha Guide',
            metaImageUrl: '',
            metaDescription: '',
            folderId: folderId,
            createdAt: 3000,
            updatedAt: 1000,
            isFavorite: false,
          ),
          tagIds: [devTagId],
        );
        await store.createUrl(
          url: Url(
            url: 'https://beta.example',
            title: 'Beta Notes',
            metaImageUrl: '',
            metaDescription: '',
            folderId: folderId,
            createdAt: 2000,
            updatedAt: 2000,
            isFavorite: false,
          ),
        );

        final bloc = DashboardBloc(
          urlStoreProvider: () => store,
          storeChanges: storeChanges.stream,
          previewImageStorage: _FakePreviewImageStorage(),
        );
        addTearDown(bloc.close);

        bloc.add(const OnInitEvent());
        final initial =
            await bloc.stream.firstWhere((s) => s is DashboardSuccessState)
                as DashboardSuccessState;
        expect(initial.sortOption, LinkSortOption.lastUpdatedNewest);
        expect(initial.urls.map((u) => u.title), [
          'Zebra Docs',
          'Beta Notes',
          'Alpha Guide',
        ]);

        // Sort Title A-Z.
        bloc.add(const OnSortOptionChanged(LinkSortOption.titleAscending));
        final sortedAsc =
            await bloc.stream.firstWhere(
                  (s) =>
                      s is DashboardSuccessState &&
                      s.sortOption == LinkSortOption.titleAscending &&
                      s.urls.first.title == 'Alpha Guide',
                )
                as DashboardSuccessState;
        expect(sortedAsc.urls.map((u) => u.title), [
          'Alpha Guide',
          'Beta Notes',
          'Zebra Docs',
        ]);

        // Switch to list view: sort order stays the same.
        bloc.add(const OnViewModeChanged(LinkViewMode.list));
        final listView =
            await bloc.stream.firstWhere(
                  (s) =>
                      s is DashboardSuccessState &&
                      s.viewMode == LinkViewMode.list,
                )
                as DashboardSuccessState;
        expect(listView.urls.map((u) => u.title), [
          'Alpha Guide',
          'Beta Notes',
          'Zebra Docs',
        ]);

        // Filter by tag keeps A-Z order.
        bloc.add(OnTagClicked(devTagId));
        final tagFiltered =
            await bloc.stream.firstWhere(
                  (s) =>
                      s is DashboardSuccessState &&
                      s.selectedTagId == devTagId &&
                      s.urls.length == 2,
                )
                as DashboardSuccessState;
        expect(tagFiltered.urls.map((u) => u.title), [
          'Alpha Guide',
          'Zebra Docs',
        ]);

        // Reset tag filter, then search keeps A-Z order on matching results.
        bloc.add(const OnTagClicked(null));
        await bloc.stream.firstWhere(
          (s) =>
              s is DashboardSuccessState &&
              s.selectedTagId == null &&
              s.urls.length == 3,
        );

        bloc.searchController.text = '.dev';
        bloc.add(const OnSearchQueryChanged());
        final searched =
            await bloc.stream.firstWhere(
                  (s) =>
                      s is DashboardSuccessState &&
                      s.urls.length == 2 &&
                      s.urls.first.title == 'Alpha Guide',
                )
                as DashboardSuccessState;
        expect(searched.sortOption, LinkSortOption.titleAscending);
        expect(searched.urls.map((u) => u.title), [
          'Alpha Guide',
          'Zebra Docs',
        ]);
      },
    );
  });
}
