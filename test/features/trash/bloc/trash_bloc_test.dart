import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:keep_links/core/data/database/entity/folder.dart';
import 'package:keep_links/core/data/database/entity/tag.dart';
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

  group('TrashBloc menu bulk actions', () {
    test(
      'OnRestoreAllClicked restores all trashed URLs and their trashed folder/tags',
      () async {
        final store = MockUrlStore();
        final folderId = await store.insertFolder(
          Folder(folderName: 'Archived', trash: true),
        );
        final tagId = await store.insertTag(
          Tag(tagName: 'ReadLater', trash: true),
        );

        await store.createUrl(
          url: Url(
            url: 'https://flutter.dev',
            title: 'Flutter',
            metaImageUrl: '',
            metaDescription: '',
            folderId: folderId,
            createdAt: 1000,
            updatedAt: 1000,
            isFavorite: false,
            trash: true,
          ),
          tagIds: [tagId],
        );
        await store.createUrl(
          url: Url(
            url: 'https://dart.dev',
            title: 'Dart',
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
        await bloc.stream.firstWhere(
          (s) => s is TrashSuccessState && s.trashedUrls.length == 2,
        );

        bloc.add(const OnRestoreAllClicked());
        final restoredState =
            await bloc.stream.firstWhere(
                  (s) =>
                      s is TrashSuccessState &&
                      !s.isProcessing &&
                      s.action is ShowToast,
                )
                as TrashSuccessState;

        expect(restoredState.action, const ShowToast('All Links Restored'));
        expect(await store.findTrashedUrls().first, isEmpty);

        final savedUrls = await store.findAllUrl().first;
        expect(savedUrls.map((u) => u.title).toSet(), {'Flutter', 'Dart'});

        final restoredFolder = await store.findFolderById(folderId);
        final restoredTag = await store.findTagById(tagId);
        expect(restoredFolder?.trash, isFalse);
        expect(restoredTag?.trash, isFalse);
      },
    );

    test(
      'OnRestoreAllClicked restores valid links when one conflicts',
      () async {
        final store = MockUrlStore();
        final defaultFolder = await store.findFolderByName('Defaults');
        final folderId = defaultFolder!.id!;

        await store.createUrl(
          url: Url(
            url: 'https://existing.dev',
            title: 'Existing',
            metaImageUrl: '',
            metaDescription: '',
            folderId: folderId,
            createdAt: 1000,
            updatedAt: 1000,
            isFavorite: false,
          ),
        );
        await store.createUrl(
          url: Url(
            url: 'https://existing.dev',
            title: 'Duplicate Trashed',
            metaImageUrl: '',
            metaDescription: '',
            folderId: folderId,
            createdAt: 2000,
            updatedAt: 2000,
            isFavorite: false,
            trash: true,
          ),
        );
        await store.createUrl(
          url: Url(
            url: 'https://fresh.dev',
            title: 'Fresh',
            metaImageUrl: '',
            metaDescription: '',
            folderId: folderId,
            createdAt: 3000,
            updatedAt: 3000,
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
        await bloc.stream.firstWhere(
          (s) => s is TrashSuccessState && s.trashedUrls.length == 2,
        );

        bloc.add(const OnRestoreAllClicked());
        final resultState =
            await bloc.stream.firstWhere(
                  (s) =>
                      s is TrashSuccessState &&
                      !s.isProcessing &&
                      s.action is ShowToast,
                )
                as TrashSuccessState;

        expect(
          resultState.action,
          const ShowToast('Restored 1 link; 1 failed'),
        );

        final remainingTrashed = await store.findTrashedUrls().first;
        expect(remainingTrashed.map((u) => u.title), ['Duplicate Trashed']);

        final savedUrls = await store.findAllUrl().first;
        expect(savedUrls.map((u) => u.title).toSet(), {'Existing', 'Fresh'});
      },
    );

    test(
      'OnDeleteAllConfirmed deletes all trashed URLs and keeps saved URLs',
      () async {
        final store = MockUrlStore();
        final defaultFolder = await store.findFolderByName('Defaults');
        final defaultFolderId = defaultFolder!.id!;
        final trashedFolderId = await store.insertFolder(
          Folder(folderName: 'OldFolder', trash: true),
        );

        await store.createUrl(
          url: Url(
            url: 'https://keep.dev',
            title: 'Keep Me',
            metaImageUrl: '',
            metaDescription: '',
            folderId: defaultFolderId,
            createdAt: 1000,
            updatedAt: 1000,
            isFavorite: false,
          ),
        );
        await store.createUrl(
          url: Url(
            url: 'https://trash1.dev',
            title: 'Trash 1',
            metaImageUrl: '',
            metaDescription: '',
            folderId: trashedFolderId,
            createdAt: 2000,
            updatedAt: 2000,
            isFavorite: false,
            trash: true,
          ),
        );
        await store.createUrl(
          url: Url(
            url: 'https://trash2.dev',
            title: 'Trash 2',
            metaImageUrl: '',
            metaDescription: '',
            folderId: defaultFolderId,
            createdAt: 3000,
            updatedAt: 3000,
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
        await bloc.stream.firstWhere(
          (s) => s is TrashSuccessState && s.trashedUrls.length == 2,
        );

        bloc.add(const OnDeleteAllConfirmed());
        final deletedState =
            await bloc.stream.firstWhere(
                  (s) =>
                      s is TrashSuccessState &&
                      !s.isProcessing &&
                      s.action is ShowToast,
                )
                as TrashSuccessState;

        expect(deletedState.action, const ShowToast('Trash Emptied'));
        expect(await store.findTrashedUrls().first, isEmpty);
        expect(await store.findFolderById(trashedFolderId), isNull);

        final savedUrls = await store.findAllUrl().first;
        expect(savedUrls.map((u) => u.title), ['Keep Me']);
      },
    );
  });
}
