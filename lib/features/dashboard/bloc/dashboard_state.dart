import 'package:equatable/equatable.dart';
import 'package:keep_links/core/data/database/entity/tag.dart';
import 'package:keep_links/core/data/database/entity/url.dart';

/// How Home lays out the links.
enum DashboardViewMode { thumbnail, list }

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
    this.searchQuery = '',
    this.selectedTagId,
    this.viewMode = DashboardViewMode.thumbnail,
    this.urls = const [],
    this.tags = const [],
  });

  /// The search text, matched against each link's title and URL.
  final String searchQuery;

  /// The selected tag chip, or `null` when "All Items" is selected.
  final int? selectedTagId;

  /// The selected view. Every app start opens in the thumbnail view.
  final DashboardViewMode viewMode;

  /// The links to show.
  final List<Url> urls;

  /// The tags shown as chips, after "All Items".
  final List<Tag> tags;

  @override
  List<Object?> get props => [searchQuery, selectedTagId, viewMode, urls, tags];

  DashboardSuccessState copyWith({
    String? searchQuery,
    int? selectedTagId,
    bool clearSelectedTag = false,
    DashboardViewMode? viewMode,
    List<Url>? urls,
    List<Tag>? tags,
  }) {
    return DashboardSuccessState(
      searchQuery: searchQuery ?? this.searchQuery,
      selectedTagId: clearSelectedTag
          ? null
          : (selectedTagId ?? this.selectedTagId),
      viewMode: viewMode ?? this.viewMode,
      urls: urls ?? this.urls,
      tags: tags ?? this.tags,
    );
  }

  @override
  String toString() {
    return 'DashboardSuccessState{searchQuery: $searchQuery, selectedTagId: $selectedTagId, viewMode: $viewMode, urls: $urls, tags: $tags}';
  }
}
