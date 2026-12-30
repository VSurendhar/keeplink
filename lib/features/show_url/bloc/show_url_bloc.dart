import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/widgets.dart';
import 'package:keep_links/common/utils/link_filters.dart';
import 'package:keep_links/core/data/database/entity/tag.dart';
import 'package:keep_links/core/data/database/entity/url.dart';
import 'package:keep_links/core/data/database/entity/url_tag.dart';
import 'package:keep_links/core/data/database/url_store.dart';
import 'package:keep_links/core/data/files/preview_image_storage.dart';
import 'package:keep_links/features/logger/logger.dart';
import 'package:keep_links/features/show_url/bloc/show_url_event.dart';
import 'package:keep_links/features/show_url/bloc/show_url_state.dart';

class ShowUrlBloc extends Bloc<ShowUrlEvent, ShowUrlState> {
  ShowUrlBloc({
    required this.folderId,
    required this.urlStore,
    required this.previewImageStorage,
  }) : super(const ShowUrlLoadingState()) {
    // restartable: Retry cancels the previous stream listeners, so they never
    // run twice.
    on<OnInitEvent>(_onInit, transformer: restartable());
    // restartable: each keystroke cancels the waiting handler (a debounce).
    on<OnSearchQueryChanged>(_onSearchQueryChanged, transformer: restartable());
    on<OnTagClicked>(_onTagClicked);
    on<OnViewModeChanged>(_onViewModeChanged);
    on<OnSortOptionChanged>(_onSortOptionChanged);
  }

  static const _searchDebounce = Duration(milliseconds: 300);

  final int folderId;
  final UrlStore urlStore;
  final PreviewImageStorage previewImageStorage;

  final searchController = TextEditingController();

  List<Url>? _urls;
  List<Tag>? _tags;
  List<UrlTag>? _urlTags;

  Future<void> _onInit(OnInitEvent event, Emitter<ShowUrlState> emit) async {
    _urls = null;
    _tags = null;
    _urlTags = null;
    searchController.clear();
    emit(const ShowUrlLoadingState());
    try {
      await previewImageStorage.resolveDirectory();
    } catch (e, st) {
      logError('Failed to resolve the preview image folder', e, stackTrace: st);
    }

    await Future.wait([
      emit.forEach<List<Url>>(
        urlStore.findAllUrl(),
        onData: (urls) {
          _urls = urls.where((url) => url.folderId == folderId).toList();
          return _resolveState();
        },
        onError: (e, st) => _onStreamError('links', e, st),
      ),
      emit.forEach<List<Tag>>(
        urlStore.findAllTags(),
        onData: (tags) {
          _tags = tags;
          return _resolveState();
        },
        onError: (e, st) => _onStreamError('tags', e, st),
      ),
      emit.forEach<List<UrlTag>>(
        urlStore.findAllUrlTags(),
        onData: (urlTags) {
          _urlTags = urlTags;
          return _resolveState();
        },
        onError: (e, st) => _onStreamError('link tags', e, st),
      ),
    ]);
  }

  Future<void> _onSearchQueryChanged(
    OnSearchQueryChanged event,
    Emitter<ShowUrlState> emit,
  ) async {
    if (state is! ShowUrlSuccessState) return;
    await Future<void>.delayed(_searchDebounce);
    emit(_resolveState());
  }

  void _onTagClicked(OnTagClicked event, Emitter<ShowUrlState> emit) {
    final state = this.state;
    if (state is! ShowUrlSuccessState) return;
    final tagId = event.tagId;
    emit(state.copyWith(selectedTagId: tagId, clearSelectedTag: tagId == null));
    emit(_resolveState());
  }

  void _onViewModeChanged(OnViewModeChanged event, Emitter<ShowUrlState> emit) {
    final state = this.state;
    if (state is! ShowUrlSuccessState) return;
    emit(state.copyWith(viewMode: event.viewMode));
  }

  void _onSortOptionChanged(
    OnSortOptionChanged event,
    Emitter<ShowUrlState> emit,
  ) {
    final state = this.state;
    if (state is! ShowUrlSuccessState) return;
    emit(state.copyWith(sortOption: event.sortOption));
    emit(_resolveState());
  }

  @override
  Future<void> close() {
    searchController.dispose();
    return super.close();
  }

  ShowUrlState _onStreamError(String what, Object e, StackTrace st) {
    logError('Failed to load the folder $what', e, stackTrace: st);
    return const ShowUrlErrorState();
  }

  /// Only Retry leaves the error state, because the failed stream's list is
  /// stale.
  ShowUrlState _resolveState() {
    final state = this.state;
    if (state is ShowUrlErrorState) return state;

    final urls = _urls;
    final tags = _tags;
    final urlTags = _urlTags;
    if (urls == null || tags == null || urlTags == null) return state;

    final current = state is ShowUrlSuccessState
        ? state
        : const ShowUrlSuccessState();
    final filtered = LinkFilters.filterByTagAndSearch(
      urls: urls,
      tags: tags,
      urlTags: urlTags,
      selectedTagId: current.selectedTagId,
      searchQuery: searchController.text,
      sortOption: current.sortOption,
    );

    return current.copyWith(
      urls: filtered.visibleUrls,
      tags: filtered.chipTags,
      selectedTagId: filtered.selectedTagId,
      clearSelectedTag: filtered.selectedTagId == null,
    );
  }
}
