import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/widgets.dart';
import 'package:keep_links/common/utils/link_filters.dart';
import 'package:keep_links/core/data/database/entity/folder.dart';
import 'package:keep_links/core/data/database/entity/tag.dart';
import 'package:keep_links/core/data/database/entity/url.dart';
import 'package:keep_links/core/data/database/entity/url_tag.dart';
import 'package:keep_links/core/data/database/exception/duplicate_title_exception.dart';
import 'package:keep_links/core/data/database/exception/duplicate_url_exception.dart';
import 'package:keep_links/core/data/database/exception/folder_not_found_exception.dart';
import 'package:keep_links/core/data/database/exception/tag_not_found_exception.dart';
import 'package:keep_links/core/data/database/url_store.dart';
import 'package:keep_links/core/data/files/preview_image_storage.dart';
import 'package:keep_links/features/logger/logger.dart';
import 'package:keep_links/features/trash/bloc/trash_event.dart';
import 'package:keep_links/features/trash/bloc/trash_state.dart';

class TrashBloc extends Bloc<TrashEvent, TrashState> {
  TrashBloc({required this.urlStore, required this.previewImageStorage})
    : super(const TrashLoadingState()) {
    // restartable: Retry cancels the previous _onInit first, which stops its
    // stream listener, so it never runs twice.
    on<OnInitEvent>(_onInit, transformer: restartable());
    // restartable: each keystroke cancels the previous handler while it is
    // still waiting, so only the last one filters (a debounce).
    on<OnSearchQueryChanged>(_onSearchQueryChanged, transformer: restartable());
    on<OnRestoreClicked>(_onRestoreClicked);
    on<OnDeleteConfirmed>(_onDeleteConfirmed);
    on<OnEmptyTrashConfirmed>(_onEmptyTrashConfirmed);
    on<OnActionHandled>(_onActionHandled);
  }

  static const _searchDebounce = Duration(milliseconds: 300);
  final UrlStore urlStore;
  final PreviewImageStorage previewImageStorage;
  final searchController = TextEditingController();
  List<TrashedUrl>? _allTrashedUrls;

  /// Loads the trash and keeps it up to date, until the BLoC closes.
  ///
  /// The preview image folder is resolved first, so the cards can build image
  /// paths. If that fails, the cards show placeholders instead.
  ///
  /// `emit.forEach` has no `onError`, so a stream error stops listening and is
  /// handled in the `catch`. Retrying starts listening again.
  Future<void> _onInit(OnInitEvent event, Emitter<TrashState> emit) async {
    _allTrashedUrls = null;
    searchController.clear();
    emit(const TrashLoadingState());
    try {
      await previewImageStorage.resolveDirectory();
    } catch (e, st) {
      logError('Failed to resolve the preview image folder', e, stackTrace: st);
    }

    try {
      await emit.forEach(
        _watchTrashedUrls(urlStore),
        onData: (trashedUrls) {
          _allTrashedUrls = trashedUrls;
          return _resolveState();
        },
      );
    } catch (e, st) {
      logError('Failed to load the trash', e, stackTrace: st);
      emit(const TrashErrorState());
    }
  }

  Future<void> _onSearchQueryChanged(
    OnSearchQueryChanged event,
    Emitter<TrashState> emit,
  ) async {
    if (state is! TrashSuccessState) return;
    await Future<void>.delayed(_searchDebounce);
    emit(_resolveState());
  }

  Future<void> _onRestoreClicked(
    OnRestoreClicked event,
    Emitter<TrashState> emit,
  ) {
    return _runOperation(
      emit,
      operation: () => urlStore.restoreUrl(event.urlId),
      successMessage: 'Link Restored',
      logMessage: 'Failed to restore URL ${event.urlId}',
      failureMessageOf: (e) => switch (e) {
        DuplicateUrlException() => 'Duplicate link found',
        DuplicateTitleException() => 'Duplicate title found',
        FolderNotFoundException() => 'Folder does not exist',
        TagNotFoundException() => 'Tag does not exist',
        _ => 'Error While Restoring Link',
      },
    );
  }

  Future<void> _onDeleteConfirmed(
    OnDeleteConfirmed event,
    Emitter<TrashState> emit,
  ) {
    return _runOperation(
      emit,
      operation: () => urlStore.deleteTrashedUrl(event.urlId),
      successMessage: 'Link Deleted',
      logMessage: 'Failed to delete URL ${event.urlId}',
      failureMessageOf: (_) => 'Error While Deleting Link',
    );
  }

  Future<void> _onEmptyTrashConfirmed(
    OnEmptyTrashConfirmed event,
    Emitter<TrashState> emit,
  ) {
    return _runOperation(
      emit,
      operation: urlStore.emptyTrash,
      successMessage: 'Trash Emptied',
      logMessage: 'Failed to empty the trash',
      failureMessageOf: (_) => 'Error While Emptying Trash',
    );
  }

  /// Runs [operation] while [TrashSuccessState.isProcessing] is set, then shows
  /// [successMessage], or logs the error with [logMessage] and shows the
  /// message [failureMessageOf] returns for it.
  ///
  /// Does nothing unless the trash is shown and no other operation is running.
  /// The list updates itself from the store's stream.
  Future<void> _runOperation(
    Emitter<TrashState> emit, {
    required Future<void> Function() operation,
    required String successMessage,
    required String logMessage,
    required String Function(Object error) failureMessageOf,
  }) async {
    final current = state;
    if (current is! TrashSuccessState || current.isProcessing) return;

    emit(current.copyWith(isProcessing: true));
    TrashAction action;
    try {
      await operation();
      action = ShowToast(successMessage);
    } catch (e, st) {
      logError(logMessage, e, stackTrace: st);
      action = ShowToast(failureMessageOf(e));
    }

    final latest = state;
    if (latest is TrashSuccessState) {
      emit(latest.copyWith(isProcessing: false, action: action));
    }
  }

  /// Clears the action the view has just performed. Actions only exist on
  /// [TrashSuccessState].
  void _onActionHandled(OnActionHandled event, Emitter<TrashState> emit) {
    final current = state;
    if (current is TrashSuccessState) {
      emit(current.copyWith(clearAction: true));
    }
  }

  TrashState _resolveState() {
    final allTrashedUrls = _allTrashedUrls;
    if (allTrashedUrls == null) return state;

    final query = searchController.text;
    final filtered = query.trim().isEmpty
        ? allTrashedUrls
        : allTrashedUrls
              .where(
                (trashedUrl) =>
                    LinkFilters.matchesSearch(trashedUrl.url, query),
              )
              .toList();

    final current = state;
    final success = current is TrashSuccessState
        ? current
        : const TrashSuccessState();
    return success.copyWith(
      trashedUrls: filtered,
      hasAnyTrashedUrls: allTrashedUrls.isNotEmpty,
    );
  }

  @override
  Future<void> close() {
    searchController.dispose();
    return super.close();
  }

  /// The trashed URLs with their folder and tags, kept up to date.
  Stream<List<TrashedUrl>> _watchTrashedUrls(UrlStore urlStore) {
    return urlStore.findTrashedUrls().asyncMap(
      (urls) async => _buildTrashedUrls(
        urls: urls,
        folders: await urlStore.findFoldersOfTrashedUrls(),
        tags: await urlStore.findTagsOfTrashedUrls(),
        urlTags: await urlStore.findUrlTagsOfTrashedUrls(),
      ),
    );
  }

  /// Combines each URL in [urls] with its folder and tags, keeping the
  /// order of [urls].
  ///
  /// A URL whose folder isn't in [folders] is left out: it was deleted
  /// after [urls] was read, and the next emission no longer has it.
  List<TrashedUrl> _buildTrashedUrls({
    required List<Url> urls,
    required List<Folder> folders,
    required List<Tag> tags,
    required List<UrlTag> urlTags,
  }) {
    final folderById = {for (final folder in folders) folder.id: folder};
    final tagById = {for (final tag in tags) tag.id: tag};
    final tagsByUrlId = <int, List<Tag>>{};
    for (final urlTag in urlTags) {
      final tag = tagById[urlTag.tagId];
      if (tag != null) {
        tagsByUrlId.putIfAbsent(urlTag.urlId, () => []).add(tag);
      }
    }

    final trashedUrls = <TrashedUrl>[];
    for (final url in urls) {
      final folder = folderById[url.folderId];
      if (folder == null) continue;
      trashedUrls.add(
        TrashedUrl(
          url: url,
          folder: folder,
          tags: tagsByUrlId[url.id] ?? const [],
        ),
      );
    }
    return trashedUrls;
  }
}

/// A URL in the trash with the folder and tags it returns to when restored.
class TrashedUrl {
  TrashedUrl({required this.url, required this.folder, required this.tags});

  final Url url;

  /// May be trashed itself.
  final Folder folder;

  /// Any of them may be trashed.
  final List<Tag> tags;

  @override
  String toString() {
    return 'TrashedUrl{url: $url, folder: $folder, tags: $tags}';
  }
}
