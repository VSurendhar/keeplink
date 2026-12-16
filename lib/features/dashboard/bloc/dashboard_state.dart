import 'package:equatable/equatable.dart';
import 'package:keep_links/common/models/link_sort_option.dart';
import 'package:keep_links/common/models/link_view_mode.dart';
import 'package:keep_links/core/data/database/entity/tag.dart';
import 'package:keep_links/core/data/database/entity/url.dart';

sealed class DashboardState extends Equatable {
  const DashboardState();

  @override
  List<Object?> get props => [];
}

/// The links and tags are being loaded.
final class DashboardLoadingState extends DashboardState {
  const DashboardLoadingState();
}

/// The links and tags couldn't be loaded.
final class DashboardErrorState extends DashboardState {
  const DashboardErrorState();
}

/// The links and tags are loaded and shown.
final class DashboardSuccessState extends DashboardState {
  const DashboardSuccessState({
    this.selectedTagId,
    this.viewMode = LinkViewMode.thumbnail,
    this.sortOption = LinkSortOption.lastUpdatedNewest,
    this.urls = const [],
    this.tags = const [],
  });

  /// The selected tag chip, or `null` when "All Items" is selected.
  final int? selectedTagId;

  /// The selected view. Every app start opens in the thumbnail view.
  final LinkViewMode viewMode;

  /// How [urls] are ordered.
  final LinkSortOption sortOption;

  /// The links to show.
  final List<Url> urls;

  /// The tags shown as chips, after "All Items".
  final List<Tag> tags;

  @override
  List<Object?> get props => [selectedTagId, viewMode, sortOption, urls, tags];

  DashboardSuccessState copyWith({
    int? selectedTagId,
    bool clearSelectedTag = false,
    LinkViewMode? viewMode,
    LinkSortOption? sortOption,
    List<Url>? urls,
    List<Tag>? tags,
  }) {
    return DashboardSuccessState(
      selectedTagId: clearSelectedTag
          ? null
          : (selectedTagId ?? this.selectedTagId),
      viewMode: viewMode ?? this.viewMode,
      sortOption: sortOption ?? this.sortOption,
      urls: urls ?? this.urls,
      tags: tags ?? this.tags,
    );
  }

  @override
  String toString() {
    return 'DashboardSuccessState{selectedTagId: $selectedTagId, viewMode: $viewMode, sortOption: $sortOption, urls: $urls, tags: $tags}';
  }
}
