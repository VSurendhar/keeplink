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

/// The links of one folder, filtered by one tag and a search.
class ShowUrlBloc extends Bloc<ShowUrlEvent, ShowUrlState> {
  ShowUrlBloc({
    required this.folderId,
    required this.urlStore,
    required this.previewImageStorage,
  }) : super(const ShowUrlLoadingState()) {
    // restartable: Retry cancels the previous _onInit first, which stops its
    // stream listeners, so they never run twice.
    on<OnInitEvent>(_onInit, transformer: restartable());
    // restartable: each keystroke cancels the previous handler while it is
    // still waiting, so only the last one filters (a debounce).
    on<OnSearchQueryChanged>(_onSearchQueryChanged, transformer: restartable());
    on<OnTagClicked>(_onTagClicked);
    on<OnViewModeChanged>(_onViewModeChanged);
    on<OnSortOptionChanged>(_onSortOptionChanged);
  }

  /// How long the search waits after the last keystroke before filtering.
  static const _searchDebounce = Duration(milliseconds: 300);

  /// The folder whose links are shown.
  final int folderId;
  final UrlStore urlStore;
  final PreviewImageStorage previewImageStorage;

  /// The search bar's text, and the only copy of it: the links are filtered
  /// by its text. The BLoC owns it so it can clear it on Retry.
  final searchController = TextEditingController();

  /// What the database streams last sent, or `null` until each stream first
  /// sends. [_urls] holds only this folder's links. The state holds only what
  /// the UI shows.
  List<Url>? _urls;
  List<Tag>? _tags;
  List<UrlTag>? _urlTags;

  /// Shows the loading state, resolves the preview image folder, then listens
  /// to the saved links, the saved tags and the URL-tag rows until the BLoC
  /// closes. The success state is shown once all three have sent, and the
  /// error state if any of them fails.
  ///
  /// If the image folder can't be resolved, the cards show placeholders.
  ///
  /// Retry starts again with no search and "All Items".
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

  /// Filters the links again after [_searchDebounce], with the text in
  /// [searchController] at that time, from the lists already held in the
  /// BLoC, without querying the database.
  ///
  /// Ignored while loading or on error, where the search bar isn't shown.
  Future<void> _onSearchQueryChanged(
    OnSearchQueryChanged event,
    Emitter<ShowUrlState> emit,
  ) async {
    if (state is! ShowUrlSuccessState) return;
    await Future<void>.delayed(_searchDebounce);
    emit(_resolveState());
  }

  /// Saves the tapped tag in the state (`null` for "All Items"), then filters
  /// the links again, keeping the search text.
  ///
  /// Ignored while loading or on error, where the tag chips aren't shown.
  void _onTagClicked(OnTagClicked event, Emitter<ShowUrlState> emit) {
    final state = this.state;
    if (state is! ShowUrlSuccessState) return;
    final tagId = event.tagId;
    emit(state.copyWith(selectedTagId: tagId, clearSelectedTag: tagId == null));
    emit(_resolveState());
  }

  /// Switches between the thumbnail and list views. The links don't change,
  /// so nothing is filtered again.
  ///
  /// Ignored while loading or on error, where the view toggle isn't shown.
  void _onViewModeChanged(OnViewModeChanged event, Emitter<ShowUrlState> emit) {
    final state = this.state;
    if (state is! ShowUrlSuccessState) return;
    emit(state.copyWith(viewMode: event.viewMode));
  }

  /// Changes the sort order and re-resolves the visible links in that order.
  ///
  /// Ignored while loading or on error, where the sort icon isn't shown.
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

  /// Logs a stream error and shows the error state.
  ShowUrlState _onStreamError(String what, Object e, StackTrace st) {
    logError('Failed to load the folder $what', e, stackTrace: st);
    return const ShowUrlErrorState();
  }

  /// Works out what the UI shows from [_urls], [_tags] and [_urlTags], with
  /// the current search and selected tag. Stays loading until all three
  /// streams have sent.
  ///
  /// Once the error state is shown, only Retry leaves it. The other streams
  /// still send data, but the failed stream's list is old.
  ShowUrlState _resolveState() {
    final state = this.state;
    if (state is ShowUrlErrorState) return state;

    final urls = _urls;
    final tags = _tags;
    final urlTags = _urlTags;
    if (urls == null || tags == null || urlTags == null) return state;

    // Keeps the tag and view mode set so far.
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
