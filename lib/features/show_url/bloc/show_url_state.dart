import 'package:equatable/equatable.dart';
import 'package:keep_links/common/models/link_sort_option.dart';
import 'package:keep_links/common/models/link_view_mode.dart';
import 'package:keep_links/core/data/database/entity/tag.dart';
import 'package:keep_links/core/data/database/entity/url.dart';

sealed class ShowUrlState extends Equatable {
  const ShowUrlState();

  @override
  List<Object?> get props => [];
}

/// The folder's links and tags are being loaded.
final class ShowUrlLoadingState extends ShowUrlState {
  const ShowUrlLoadingState();
}

/// The folder's links and tags couldn't be loaded.
final class ShowUrlErrorState extends ShowUrlState {
  const ShowUrlErrorState();
}

/// The folder's links and tags are loaded and shown.
final class ShowUrlSuccessState extends ShowUrlState {
  const ShowUrlSuccessState({
    this.selectedTagId,
    this.viewMode = LinkViewMode.thumbnail,
    this.sortOption = LinkSortOption.lastUpdatedNewest,
    this.urls = const [],
    this.tags = const [],
  });

  /// The selected tag chip, or `null` when "All Items" is selected.
  final int? selectedTagId;

  /// The selected view. The screen always opens in the thumbnail view.
  final LinkViewMode viewMode;

  /// How [urls] are ordered.
  final LinkSortOption sortOption;

  /// The folder's links to show, after the tag and search filters.
  final List<Url> urls;

  /// The tags shown as chips, after "All Items": only the ones that at least
  /// one of the folder's links has.
  final List<Tag> tags;

  @override
  List<Object?> get props => [selectedTagId, viewMode, sortOption, urls, tags];

  ShowUrlSuccessState copyWith({
    int? selectedTagId,
    bool clearSelectedTag = false,
    LinkViewMode? viewMode,
    LinkSortOption? sortOption,
    List<Url>? urls,
    List<Tag>? tags,
  }) {
    return ShowUrlSuccessState(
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
    return 'ShowUrlSuccessState{selectedTagId: $selectedTagId, viewMode: $viewMode, sortOption: $sortOption, urls: $urls, tags: $tags}';
  }
}
