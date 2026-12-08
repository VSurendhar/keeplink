import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/widgets.dart';
import 'package:keep_links/core/data/database/entity/tag.dart';
import 'package:keep_links/core/data/database/entity/url.dart';
import 'package:keep_links/core/data/database/entity/url_tag.dart';
import 'package:keep_links/core/data/database/url_store.dart';
import 'package:keep_links/core/data/files/preview_image_storage.dart';
import 'package:keep_links/features/dashboard/bloc/dashboard_event.dart';
import 'package:keep_links/features/dashboard/bloc/dashboard_state.dart';
import 'package:keep_links/features/logger/logger.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc({
    required UrlStore Function() urlStoreProvider,
    required Stream<void> storeChanges,
    required this.previewImageStorage,
  }) : _urlStoreProvider = urlStoreProvider,
       super(const DashboardLoadingState()) {
    // restartable: a new OnInitEvent (Retry, or a store switch) cancels the
    // previous _onInit first, which stops its stream listeners, so they never
    // run twice.
    on<OnInitEvent>(_onInit, transformer: restartable());
    // restartable: each keystroke cancels the previous handler while it is
    // still waiting, so only the last one filters (a debounce).
    on<OnSearchQueryChanged>(_onSearchQueryChanged, transformer: restartable());
    on<OnTagClicked>(_onTagClicked);
    on<OnViewModeChanged>(_onViewModeChanged);

    // This BLoC outlives a mock/real switch in Developer Options (the home
    // tabs stay alive in an IndexedStack), so it loads again from the new
    // store, the same way Retry does.
    _storeChangesSubscription = storeChanges.listen(
      (_) => add(const OnInitEvent()),
    );
  }

  /// How long the search waits after the last keystroke before filtering.
  static const _searchDebounce = Duration(milliseconds: 300);

  /// Gives the current store; it is read on each load, because the store can
  /// be replaced while this BLoC is alive.
  final UrlStore Function() _urlStoreProvider;
  final PreviewImageStorage previewImageStorage;
  late final StreamSubscription<void> _storeChangesSubscription;

  /// The search bar's text. The BLoC owns it so it can clear the text after a
  /// link is saved, and on Retry.
  final searchController = TextEditingController();

  /// Everything the database streams last sent, unfiltered, or `null` until
  /// each stream first sends. The state holds only what the UI shows.
  List<Url>? _urls;
  List<Tag>? _tags;
  List<UrlTag>? _urlTags;

  /// Shows the loading state, resolves the preview image folder, then listens
  /// to the saved links, the saved tags and the URL-tag rows until the BLoC
  /// closes. The success state is shown once all three have sent, and the
  /// error state if any of them fails.
  ///
  /// If the folder can't be resolved, the cards show placeholders instead.
  ///
  /// A new [OnInitEvent], e.g. from Retry on the error state, stops the
  /// listeners of the previous one first, so they never run twice. It also
  /// starts again with no search and "All Items": the search box is cleared
  /// here, and the success state after loading starts with an empty search
  /// and no selected tag.
  Future<void> _onInit(OnInitEvent event, Emitter<DashboardState> emit) async {
    _urls = null;
    _tags = null;
    _urlTags = null;
    searchController.clear();
    emit(const DashboardLoadingState());
    try {
      await previewImageStorage.resolveDirectory();
    } catch (e, st) {
      logError('Failed to resolve the preview image folder', e, stackTrace: st);
    }

    final urlStore = _urlStoreProvider();
    await Future.wait([
      emit.forEach<List<Url>>(
        urlStore.findAllUrl(),
        onData: (urls) {
          final previousUrls = _urls;
          _urls = urls;
          // A new or changed link was just saved, edited, restored or
          // seeded, so "All Items" and no search make sure it isn't hidden.
          // The first load doesn't count.
          if (previousUrls != null && _hasNewOrChangedUrl(previousUrls, urls)) {
            _clearFilters(emit);
          }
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

  /// Saves the new search text in the state right away, then filters the
  /// links again after [_searchDebounce], from the lists already held in the
  /// BLoC, without querying the database.
  ///
  /// Ignored while loading or on error, where the search bar isn't shown.
  Future<void> _onSearchQueryChanged(
    OnSearchQueryChanged event,
    Emitter<DashboardState> emit,
  ) async {
    final current = state;
    if (current is! DashboardSuccessState) return;
    emit(current.copyWith(searchQuery: event.query));
    await Future<void>.delayed(_searchDebounce);
    emit(_resolveState());
  }

  /// Saves the tapped tag in the state (`null` for "All Items"), then filters
  /// the links again from the lists already held in the BLoC, keeping the
  /// search text.
  ///
  /// Ignored while loading or on error, where the tag chips aren't shown.
  void _onTagClicked(OnTagClicked event, Emitter<DashboardState> emit) {
    final current = state;
    if (current is! DashboardSuccessState) return;
    final tagId = event.tagId;
    emit(
      current.copyWith(selectedTagId: tagId, clearSelectedTag: tagId == null),
    );
    emit(_resolveState());
  }

  /// Switches between the thumbnail and list views. The links don't change,
  /// so nothing is filtered again.
  ///
  /// Ignored while loading or on error, where the view toggle isn't shown.
  void _onViewModeChanged(
    OnViewModeChanged event,
    Emitter<DashboardState> emit,
  ) {
    final current = state;
    if (current is! DashboardSuccessState) return;
    emit(current.copyWith(viewMode: event.viewMode));
  }

  /// Whether [urls] has a link that isn't in [previousUrls] exactly as it is:
  /// a new link, or one with any field changed. `Url` compares every field,
  /// so both cases are one check. A link that was only removed, e.g. moved to
  /// the trash, doesn't count.
  bool _hasNewOrChangedUrl(List<Url> previousUrls, List<Url> urls) {
    final previous = previousUrls.toSet();
    return urls.any((url) => !previous.contains(url));
  }

  /// Clears the search box and the search in the state, and selects
  /// "All Items". The links are filtered again by the caller.
  void _clearFilters(Emitter<DashboardState> emit) {
    searchController.clear();
    final current = state;
    if (current is DashboardSuccessState) {
      emit(current.copyWith(searchQuery: '', clearSelectedTag: true));
    }
  }

  @override
  Future<void> close() async {
    await _storeChangesSubscription.cancel();
    searchController.dispose();
    return super.close();
  }

  /// Logs a stream error and shows the error state.
  DashboardState _onStreamError(String what, Object e, StackTrace st) {
    logError('Failed to load the $what', e, stackTrace: st);
    return const DashboardErrorState();
  }

  /// Works out what the UI shows from [_urls], [_tags] and [_urlTags], with
  /// the current search query and selected tag. Stays loading until all three
  /// streams have sent, and stays in the error state until Retry.
  ///
  /// `findAllUrl()` and `findAllTags()` already leave out trashed links and
  /// tags, but `findAllUrlTags()` also has the rows of trashed links.
  DashboardState _resolveState() {
    // The error state stays until Retry sends OnInitEvent again. The three
    // streams keep listening after one of them fails, so without this, an
    // update from a stream that still works would switch back to success:
    // - the UI would flicker between error and success;
    // - the failed stream's list would be its last, stale value;
    // - the search, selected tag and view mode would reset, because the
    //   success state is rebuilt from scratch after the error state.
    if (state is DashboardErrorState) return state;

    final urls = _urls;
    final tags = _tags;
    final urlTags = _urlTags;
    if (urls == null || tags == null || urlTags == null) return state;

    final savedUrlTags = _savedUrlTags(urls, urlTags);
    final tagsWithSavedUrls = _tagsWithSavedUrls(tags, savedUrlTags);

    final current = _successState;
    final selectedTagId = current.selectedTagId;
    final isSelectedTagVisible = tagsWithSavedUrls.any(
      (tag) => tag.id == selectedTagId,
    );
    final tagId = isSelectedTagVisible ? selectedTagId : null;

    return current.copyWith(
      urls: _filterUrls(
        urls,
        savedUrlTags,
        tagId: tagId,
        searchQuery: current.searchQuery,
      ),
      tags: tagsWithSavedUrls,
      selectedTagId: tagId,
      clearSelectedTag: tagId == null,
    );
  }

  /// The rows of [urlTags] that belong to a saved link in [urls].
  List<UrlTag> _savedUrlTags(List<Url> urls, List<UrlTag> urlTags) {
    final savedUrlIds = urls.map((url) => url.id).nonNulls.toSet();
    return urlTags
        .where((urlTag) => savedUrlIds.contains(urlTag.urlId))
        .toList();
  }

  /// The tags in [tags] that at least one saved link uses.
  List<Tag> _tagsWithSavedUrls(List<Tag> tags, List<UrlTag> savedUrlTags) {
    final usedTagIds = savedUrlTags.map((urlTag) => urlTag.tagId).toSet();
    return tags.where((tag) => usedTagIds.contains(tag.id)).toList();
  }

  /// The links in [urls] that have the tag [tagId] (any tag when `null`) and
  /// whose title or URL contains [searchQuery], ignoring case.
  List<Url> _filterUrls(
    List<Url> urls,
    List<UrlTag> savedUrlTags, {
    required int? tagId,
    required String searchQuery,
  }) {
    final taggedUrlIds = tagId == null
        ? null
        : savedUrlTags
              .where((urlTag) => urlTag.tagId == tagId)
              .map((urlTag) => urlTag.urlId)
              .toSet();
    final query = searchQuery.trim().toLowerCase();

    return urls.where((url) {
      if (taggedUrlIds != null && !taggedUrlIds.contains(url.id)) return false;
      if (query.isEmpty) return true;
      return url.title.toLowerCase().contains(query) ||
          url.url.toLowerCase().contains(query);
    }).toList();
  }

  /// The current state if it is a success state, otherwise a new one, so
  /// `copyWith` keeps the search, tag and view mode set so far.
  DashboardSuccessState get _successState {
    final current = state;
    return current is DashboardSuccessState
        ? current
        : const DashboardSuccessState();
  }
}
