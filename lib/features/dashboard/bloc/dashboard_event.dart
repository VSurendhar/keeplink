import 'package:equatable/equatable.dart';
import 'package:keep_links/common/models/link_sort_option.dart';
import 'package:keep_links/common/models/link_view_mode.dart';

sealed class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object?> get props => [];
}

/// Triggered when the page opens, to start listening to the links and tags.
final class OnInitEvent extends DashboardEvent {
  const OnInitEvent();
}

/// Triggered when the search text changes. The text is read from
/// `DashboardBloc.searchController`.
final class OnSearchQueryChanged extends DashboardEvent {
  const OnSearchQueryChanged();
}

/// Triggered when a view toggle icon is tapped, with the view it switches to.
final class OnViewModeChanged extends DashboardEvent {
  const OnViewModeChanged(this.viewMode);

  final LinkViewMode viewMode;

  @override
  List<Object?> get props => [viewMode];
}

/// Triggered when a sort option is selected from the sort menu.
final class OnSortOptionChanged extends DashboardEvent {
  const OnSortOptionChanged(this.sortOption);

  final LinkSortOption sortOption;

  @override
  List<Object?> get props => [sortOption];
}

/// Triggered when a tag chip is tapped. [tagId] is `null` for "All Items",
/// which shows all the links; otherwise only the links with that tag are
/// shown.
final class OnTagClicked extends DashboardEvent {
  const OnTagClicked(this.tagId);

  final int? tagId;

  @override
  List<Object?> get props => [tagId];
}
