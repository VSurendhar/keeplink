import 'package:equatable/equatable.dart';
import 'package:keep_links/common/models/link_sort_option.dart';
import 'package:keep_links/common/models/link_view_mode.dart';

sealed class DashboardEvent extends Equatable {
  const DashboardEvent();

  @override
  List<Object?> get props => [];
}

final class OnInitEvent extends DashboardEvent {
  const OnInitEvent();
}

final class OnSearchQueryChanged extends DashboardEvent {
  const OnSearchQueryChanged();
}

final class OnViewModeChanged extends DashboardEvent {
  const OnViewModeChanged(this.viewMode);

  final LinkViewMode viewMode;

  @override
  List<Object?> get props => [viewMode];
}

final class OnSortOptionChanged extends DashboardEvent {
  const OnSortOptionChanged(this.sortOption);

  final LinkSortOption sortOption;

  @override
  List<Object?> get props => [sortOption];
}

final class OnTagClicked extends DashboardEvent {
  const OnTagClicked(this.tagId);

  final int? tagId;

  @override
  List<Object?> get props => [tagId];
}
