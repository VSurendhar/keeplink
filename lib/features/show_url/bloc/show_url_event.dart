import 'package:equatable/equatable.dart';
import 'package:keep_links/common/models/link_sort_option.dart';
import 'package:keep_links/common/models/link_view_mode.dart';

sealed class ShowUrlEvent extends Equatable {
  const ShowUrlEvent();

  @override
  List<Object?> get props => [];
}

/// Triggered when the page opens, and by Retry, to start listening to the
/// folder's links and their tags.
final class OnInitEvent extends ShowUrlEvent {
  const OnInitEvent();
}

/// Triggered when the search text changes. The text is read from
/// `ShowUrlBloc.searchController`.
final class OnSearchQueryChanged extends ShowUrlEvent {
  const OnSearchQueryChanged();
}

/// Triggered when a view toggle icon is tapped, with the view it switches to.
final class OnViewModeChanged extends ShowUrlEvent {
  const OnViewModeChanged(this.viewMode);

  final LinkViewMode viewMode;

  @override
  List<Object?> get props => [viewMode];
}

/// Triggered when a sort option is selected from the sort menu.
final class OnSortOptionChanged extends ShowUrlEvent {
  const OnSortOptionChanged(this.sortOption);

  final LinkSortOption sortOption;

  @override
  List<Object?> get props => [sortOption];
}

/// Triggered when a tag chip is tapped. [tagId] is `null` for "All Items",
/// which shows all the folder's links; otherwise only the ones with that tag
/// are shown.
final class OnTagClicked extends ShowUrlEvent {
  const OnTagClicked(this.tagId);

  final int? tagId;

  @override
  List<Object?> get props => [tagId];
}
