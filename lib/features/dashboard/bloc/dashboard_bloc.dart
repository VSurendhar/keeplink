import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:bloc_concurrency/bloc_concurrency.dart';
import 'package:flutter/widgets.dart';
import 'package:keep_links/common/utils/link_filters.dart';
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
    // restartable: a new OnInitEvent cancels the previous stream listeners, so
    // they never run twice.
    on<OnInitEvent>(_onInit, transformer: restartable());
    // restartable: each keystroke cancels the waiting handler (a debounce).
    on<OnSearchQueryChanged>(_onSearchQueryChanged, transformer: restartable());
    on<OnTagClicked>(_onTagClicked);
    on<OnViewModeChanged>(_onViewModeChanged);
    on<OnSortOptionChanged>(_onSortOptionChanged);

    // This BLoC outlives a mock/real store switch (IndexedStack), so it loads
    // again from the new store.
    _storeChangesSubscription = storeChanges.listen(
      (_) => add(const OnInitEvent()),
    );
  }

  static const _searchDebounce = Duration(milliseconds: 300);

  /// A getter, because the store can be replaced while this BLoC is alive.
  final UrlStore Function() _urlStoreProvider;
  final PreviewImageStorage previewImageStorage;
  late final StreamSubscription<void> _storeChangesSubscription;

  /// The only copy of the search text; owned here so the BLoC can clear it.
  final searchController = TextEditingController();

  List<Url>? _urls;
  List<Tag>? _tags;
  List<UrlTag>? _urlTags;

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
          // Reset the filters so a new or changed link isn't hidden. The first
          // load doesn't count.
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

  Future<void> _onSearchQueryChanged(
    OnSearchQueryChanged event,
    Emitter<DashboardState> emit,
  ) async {
    if (state is! DashboardSuccessState) return;
    await Future<void>.delayed(_searchDebounce);
    emit(_resolveState());
  }

  void _onTagClicked(OnTagClicked event, Emitter<DashboardState> emit) {
    final current = state;
    if (current is! DashboardSuccessState) return;
    final tagId = event.tagId;
    emit(
      current.copyWith(selectedTagId: tagId, clearSelectedTag: tagId == null),
    );
    emit(_resolveState());
  }

  void _onViewModeChanged(
    OnViewModeChanged event,
    Emitter<DashboardState> emit,
  ) {
    final current = state;
    if (current is! DashboardSuccessState) return;
    emit(current.copyWith(viewMode: event.viewMode));
  }

  void _onSortOptionChanged(
    OnSortOptionChanged event,
    Emitter<DashboardState> emit,
  ) {
    final current = state;
    if (current is! DashboardSuccessState) return;
    emit(current.copyWith(sortOption: event.sortOption));
    emit(_resolveState());
  }

  bool _hasNewOrChangedUrl(List<Url> previousUrls, List<Url> urls) {
    final previous = previousUrls.toSet();
    return urls.any((url) => !previous.contains(url));
  }

  void _clearFilters(Emitter<DashboardState> emit) {
    searchController.clear();
    final current = state;
    if (current is DashboardSuccessState) {
      emit(current.copyWith(clearSelectedTag: true));
    }
  }

  @override
  Future<void> close() async {
    await _storeChangesSubscription.cancel();
    searchController.dispose();
    return super.close();
  }

  DashboardState _onStreamError(String what, Object e, StackTrace st) {
    logError('Failed to load the $what', e, stackTrace: st);
    return const DashboardErrorState();
  }

  DashboardState _resolveState() {
    // The error state stays until Retry. The other streams keep emitting, which
    // would flicker back to success with stale data and reset the filters.
    if (state is DashboardErrorState) return state;

    final urls = _urls;
    final tags = _tags;
    final urlTags = _urlTags;
    if (urls == null || tags == null || urlTags == null) return state;

    final current = _successState;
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

  DashboardSuccessState get _successState {
    final current = state;
    return current is DashboardSuccessState
        ? current
        : const DashboardSuccessState();
  }
}
