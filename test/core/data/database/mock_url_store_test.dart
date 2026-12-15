import 'package:flutter_test/flutter_test.dart';
import 'package:keep_links/core/data/database/entity/folder.dart';
import 'package:keep_links/core/data/database/entity/url.dart';
import 'package:keep_links/core/data/database/mock_url_store.dart';

void main() {
  group('MockUrlStore.deleteFolderAndMoveUrls', () {
    test(
      'updates updatedAt for moved saved URLs and leaves trashed and other URLs untouched',
      () async {
        final store = MockUrlStore();
        final defaultFolder = await store.findFolderByName('Defaults');
        final defaultFolderId = defaultFolder!.id!;
        final workFolderId = await store.insertFolder(
          Folder(folderName: 'Work'),
        );

        const initialUpdatedAt = 1000;
        final savedInWorkId = await store.createUrl(
          url: Url(
            url: 'https://work.example/1',
            title: 'Work Link',
            metaImageUrl: '',
            metaDescription: '',
            folderId: workFolderId,
            createdAt: initialUpdatedAt,
            updatedAt: initialUpdatedAt,
            isFavorite: false,
          ),
        );
        final trashedInWorkId = await store.createUrl(
          url: Url(
            url: 'https://work.example/trashed',
            title: 'Trashed Work Link',
            metaImageUrl: '',
            metaDescription: '',
            folderId: workFolderId,
            createdAt: initialUpdatedAt,
            updatedAt: initialUpdatedAt,
            isFavorite: false,
            trash: true,
          ),
        );
        final savedInDefaultsId = await store.createUrl(
          url: Url(
            url: 'https://defaults.example/1',
            title: 'Defaults Link',
            metaImageUrl: '',
            metaDescription: '',
            folderId: defaultFolderId,
            createdAt: 2000,
            updatedAt: 2000,
            isFavorite: false,
          ),
        );

        final beforeDelete = DateTime.now().millisecondsSinceEpoch;
        await store.deleteFolderAndMoveUrls(
          sourceFolderId: workFolderId,
          targetFolderId: defaultFolderId,
        );
        final afterDelete = DateTime.now().millisecondsSinceEpoch;

        final movedUrl = await store.findUrlById(savedInWorkId);
        expect(movedUrl, isNotNull);
        expect(movedUrl!.folderId, defaultFolderId);
        expect(movedUrl.updatedAt, greaterThanOrEqualTo(beforeDelete));
        expect(movedUrl.updatedAt, lessThanOrEqualTo(afterDelete));

        final trashedUrl = await store.findUrlById(trashedInWorkId);
        expect(trashedUrl, isNotNull);
        expect(trashedUrl!.folderId, workFolderId);
        expect(trashedUrl.updatedAt, initialUpdatedAt);

        final untouchedUrl = await store.findUrlById(savedInDefaultsId);
        expect(untouchedUrl, isNotNull);
        expect(untouchedUrl!.folderId, defaultFolderId);
        expect(untouchedUrl.updatedAt, 2000);

        final allUrls = await store.findAllUrl().first;
        expect(allUrls.map((url) => url.id), [
          savedInWorkId,
          savedInDefaultsId,
        ]);
      },
    );
  });
}
