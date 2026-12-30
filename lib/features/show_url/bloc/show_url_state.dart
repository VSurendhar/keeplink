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

final class ShowUrlLoadingState extends ShowUrlState {
  const ShowUrlLoadingState();
}

final class ShowUrlErrorState extends ShowUrlState {
  const ShowUrlErrorState();
}

final class ShowUrlSuccessState extends ShowUrlState {
  const ShowUrlSuccessState({
    this.selectedTagId,
    this.viewMode = LinkViewMode.thumbnail,
    this.sortOption = LinkSortOption.lastUpdatedNewest,
    this.urls = const [],
    this.tags = const [],
  });

  final int? selectedTagId;

  final LinkViewMode viewMode;

  final LinkSortOption sortOption;

  final List<Url> urls;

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
