import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:keep_links/core/data/database/entity/folder.dart';
import 'package:keep_links/core/data/database/entity/url.dart';
import 'package:keep_links/core/data/database/url_store.dart';
import 'package:keep_links/features/folder/bloc/folder_event.dart';
import 'package:keep_links/features/folder/bloc/folder_state.dart';
import 'package:keep_links/features/logger/logger.dart';

typedef FoldersAndUrls = ({List<Folder> folders, List<Url> urls});

class FolderBloc extends Bloc<FolderEvent, FolderState> {
  FolderBloc({
    required UrlStore Function() urlStoreProvider,
    required Stream<void> storeChanges,
  }) : _urlStoreProvider = urlStoreProvider,
       _storeChanges = storeChanges,
       super(const FolderLoadingState()) {
    on<OnInitEvent>(_onInit);
    on<OnRefreshClicked>(_onRefreshClicked);
    on<OnCreateFolderClicked>(_onCreateFolderClicked);
    on<OnActionHandled>(_onActionHandled);
  }

  final UrlStore Function() _urlStoreProvider;

  final Stream<void> _storeChanges;

  final StreamController<void> _refreshController =
      StreamController<void>.broadcast();

  @override
  Future<void> close() async {
    await super.close();
    await _refreshController.close();
  }

  /// `emit.forEach` has no `onError`, so a stream error stops listening and
  /// lands in the `catch`; retrying listens again.
  Future<void> _onInit(OnInitEvent event, Emitter<FolderState> emit) async {
    emit(const FolderLoadingState());
    try {
      await emit.forEach(
        _watchFoldersAndUrls(),
        onData: (data) => _buildSuccessState(data.folders, data.urls),
      );
    } catch (e, st) {
      logError('Failed to load folders', e, stackTrace: st);
      emit(const FolderErrorState());
    }
  }

  void _onRefreshClicked(OnRefreshClicked event, Emitter<FolderState> emit) {
    final hasFailed = state is FolderErrorState;
    emit(const FolderLoadingState());
    if (hasFailed) {
      add(const OnInitEvent());
    } else {
      _refreshController.add(null);
    }
  }

  /// Re-subscribes when the store is replaced, because this BLoC outlives the
  /// switch (IndexedStack).
  Stream<FoldersAndUrls> _watchFoldersAndUrls() {
    return Stream.multi((controller) {
      StreamSubscription<FoldersAndUrls>? dataSubscription;

      void listenToCurrentStore() {
        dataSubscription?.cancel();
        try {
          final urlStore = _urlStoreProvider();
          dataSubscription = _combineLatest(
            urlStore.findAllFolders(),
            urlStore.findAllUrl(),
          ).listen(controller.add, onError: controller.addError);
        } catch (e, st) {
          controller.addError(e, st);
        }
      }

      final changesSubscription = _storeChanges.listen(
        (_) => listenToCurrentStore(),
        onError: controller.addError,
      );
      final refreshSubscription = _refreshController.stream.listen(
        (_) => listenToCurrentStore(),
      );
      controller.onCancel = () async {
        await refreshSubscription.cancel();
        await changesSubscription.cancel();
        await dataSubscription?.cancel();
      };
      listenToCurrentStore();
    });
  }

  Stream<FoldersAndUrls> _combineLatest(
    Stream<List<Folder>> folderStream,
    Stream<List<Url>> urlStream,
  ) {
    return Stream.multi((controller) {
      List<Folder>? latestFolders;
      List<Url>? latestUrls;

      void addLatest() {
        final folders = latestFolders;
        final urls = latestUrls;
        if (folders != null && urls != null) {
          controller.add((folders: folders, urls: urls));
        }
      }

      final folderSubscription = folderStream.listen((folders) {
        latestFolders = folders;
        addLatest();
      }, onError: controller.addError);
      final urlSubscription = urlStream.listen((urls) {
        latestUrls = urls;
        addLatest();
      }, onError: controller.addError);

      controller.onCancel = () =>
          Future.wait([folderSubscription.cancel(), urlSubscription.cancel()]);
    });
  }

  FolderSuccessState _buildSuccessState(List<Folder> folders, List<Url> urls) {
    final current = state;
    final success = current is FolderSuccessState
        ? current
        : const FolderSuccessState();
    return success.copyWith(
      folderItemsList: _buildFolderItems(folders, urls),
      totalAvailableUrl: urls.length,
    );
  }

  void _onCreateFolderClicked(
    OnCreateFolderClicked event,
    Emitter<FolderState> emit,
  ) {
    final current = state;
    if (current is FolderSuccessState) {
      emit(current.copyWith(action: const ShowCreateFolderSheet()));
    }
  }

  void _onActionHandled(OnActionHandled event, Emitter<FolderState> emit) {
    final current = state;
    if (current is FolderSuccessState) {
      emit(current.copyWith(clearAction: true));
    }
  }

  List<FolderItem> _buildFolderItems(List<Folder> folders, List<Url> urls) {
    final urlCountByFolderId = UrlStore.countById(
      urls.map((url) => url.folderId),
    );
    final firstUrlByFolderId = _findFirstUrlPerFolder(urls);

    return folders.map((folder) {
      final id = folder.id;
      return FolderItem(
        folder: folder,
        totalUrl: id == null ? 0 : (urlCountByFolderId[id] ?? 0),
        firstUrl: id == null ? null : firstUrlByFolderId[id]?.url,
      );
    }).toList();
  }

  Map<int, Url> _findFirstUrlPerFolder(List<Url> urls) {
    final firstUrlByFolderId = <int, Url>{};
    for (final url in urls) {
      final current = firstUrlByFolderId[url.folderId];
      if (current == null || url.createdAt < current.createdAt) {
        firstUrlByFolderId[url.folderId] = url;
      }
    }
    return firstUrlByFolderId;
  }
}
