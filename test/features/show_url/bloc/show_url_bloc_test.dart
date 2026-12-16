import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:keep_links/common/models/link_sort_option.dart';
import 'package:keep_links/common/models/link_view_mode.dart';
import 'package:keep_links/core/data/database/entity/folder.dart';
import 'package:keep_links/core/data/database/entity/url.dart';
import 'package:keep_links/core/data/database/mock_url_store.dart';
import 'package:keep_links/core/data/files/preview_image_storage.dart';
import 'package:keep_links/features/logger/logger.dart';
import 'package:keep_links/features/show_url/bloc/show_url_bloc.dart';
import 'package:keep_links/features/show_url/bloc/show_url_event.dart';
import 'package:keep_links/features/show_url/bloc/show_url_state.dart';

class _FakePreviewImageStorage extends PreviewImageStorage {
  @override
  Future<Directory> resolveDirectory() async => Directory.systemTemp;
}

void main() {
  setUpAll(initLogger);

  group('ShowUrlBloc sort', () {
    test(
      'sorts folder links and preserves sort order across search and view mode',
      () async {
        final store = MockUrlStore();
        final folderId = await store.insertFolder(Folder(folderName: 'Work'));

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

        final bloc = ShowUrlBloc(
          folderId: folderId,
          urlStore: store,
          previewImageStorage: _FakePreviewImageStorage(),
        );
        addTearDown(bloc.close);

        bloc.add(const OnInitEvent());
        final initial =
            await bloc.stream.firstWhere((s) => s is ShowUrlSuccessState)
                as ShowUrlSuccessState;
        expect(initial.sortOption, LinkSortOption.lastUpdatedNewest);
        expect(initial.urls.map((u) => u.title), [
          'Zebra Docs',
          'Beta Notes',
          'Alpha Guide',
        ]);

        bloc.add(const OnSortOptionChanged(LinkSortOption.createdNewest));
        final sortedCreated =
            await bloc.stream.firstWhere(
                  (s) =>
                      s is ShowUrlSuccessState &&
                      s.sortOption == LinkSortOption.createdNewest &&
                      s.urls.first.title == 'Alpha Guide',
                )
                as ShowUrlSuccessState;
        expect(sortedCreated.urls.map((u) => u.title), [
          'Alpha Guide',
          'Beta Notes',
          'Zebra Docs',
        ]);

        bloc.add(const OnViewModeChanged(LinkViewMode.list));
        final listView =
            await bloc.stream.firstWhere(
                  (s) =>
                      s is ShowUrlSuccessState &&
                      s.viewMode == LinkViewMode.list,
                )
                as ShowUrlSuccessState;
        expect(listView.urls.map((u) => u.title), [
          'Alpha Guide',
          'Beta Notes',
          'Zebra Docs',
        ]);

        bloc.searchController.text = '.dev';
        bloc.add(const OnSearchQueryChanged());
        final searched =
            await bloc.stream.firstWhere(
                  (s) =>
                      s is ShowUrlSuccessState &&
                      s.urls.length == 2 &&
                      s.urls.first.title == 'Alpha Guide',
                )
                as ShowUrlSuccessState;
        expect(searched.sortOption, LinkSortOption.createdNewest);
        expect(searched.urls.map((u) => u.title), [
          'Alpha Guide',
          'Zebra Docs',
        ]);
      },
    );
  });
}
