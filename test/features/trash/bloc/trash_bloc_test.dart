import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:keep_links/core/data/database/entity/url.dart';
import 'package:keep_links/core/data/database/mock_url_store.dart';
import 'package:keep_links/core/data/files/preview_image_storage.dart';
import 'package:keep_links/features/logger/logger.dart';
import 'package:keep_links/features/trash/bloc/trash_bloc.dart';
import 'package:keep_links/features/trash/bloc/trash_event.dart';
import 'package:keep_links/features/trash/bloc/trash_state.dart';

class _FakePreviewImageStorage extends PreviewImageStorage {
  @override
  Future<Directory> resolveDirectory() async => Directory.systemTemp;
}

void main() {
  setUpAll(initLogger);

  group('TrashBloc search', () {
    test(
      'filters trashed URLs by title and URL while keeping hasAnyTrashedUrls',
      () async {
        final store = MockUrlStore();
        final defaultFolder = await store.findFolderByName('Defaults');
        final folderId = defaultFolder!.id!;

        await store.createUrl(
          url: Url(
            url: 'https://flutter.dev/docs',
            title: 'Flutter Docs',
            metaImageUrl: '',
            metaDescription: '',
            folderId: folderId,
            createdAt: 1000,
            updatedAt: 1000,
            isFavorite: false,
            trash: true,
          ),
        );
        await store.createUrl(
          url: Url(
            url: 'https://dart.dev/guides',
            title: 'Dart Guide',
            metaImageUrl: '',
            metaDescription: '',
            folderId: folderId,
            createdAt: 2000,
            updatedAt: 2000,
            isFavorite: false,
            trash: true,
          ),
        );

        final bloc = TrashBloc(
          urlStore: store,
          previewImageStorage: _FakePreviewImageStorage(),
        );
        addTearDown(bloc.close);

        bloc.add(const OnInitEvent());
        final initialSuccess =
            await bloc.stream.firstWhere((s) => s is TrashSuccessState)
                as TrashSuccessState;
        expect(initialSuccess.trashedUrls.map((u) => u.url.title), [
          'Dart Guide',
          'Flutter Docs',
        ]);
        expect(initialSuccess.hasAnyTrashedUrls, isTrue);

        // Search by title.
        bloc.searchController.text = 'flutter';
        bloc.add(const OnSearchQueryChanged());
        final titleMatch =
            await bloc.stream.firstWhere(
                  (s) =>
                      s is TrashSuccessState &&
                      s.trashedUrls.length == 1 &&
                      s.trashedUrls.first.url.title == 'Flutter Docs',
                )
                as TrashSuccessState;
        expect(titleMatch.hasAnyTrashedUrls, isTrue);

        // Search by URL.
        bloc.searchController.text = 'dart.dev';
        bloc.add(const OnSearchQueryChanged());
        final urlMatch =
            await bloc.stream.firstWhere(
                  (s) =>
                      s is TrashSuccessState &&
                      s.trashedUrls.length == 1 &&
                      s.trashedUrls.first.url.title == 'Dart Guide',
                )
                as TrashSuccessState;
        expect(urlMatch.hasAnyTrashedUrls, isTrue);

        // Search with no matches keeps hasAnyTrashedUrls true.
        bloc.searchController.text = 'nonexistent';
        bloc.add(const OnSearchQueryChanged());
        final noMatch =
            await bloc.stream.firstWhere(
                  (s) => s is TrashSuccessState && s.trashedUrls.isEmpty,
                )
                as TrashSuccessState;
        expect(noMatch.hasAnyTrashedUrls, isTrue);
      },
    );
  });
}
