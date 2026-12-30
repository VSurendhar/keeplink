import 'package:equatable/equatable.dart';
import 'package:keep_links/common/models/link_sort_option.dart';
import 'package:keep_links/common/models/link_view_mode.dart';

sealed class ShowUrlEvent extends Equatable {
  const ShowUrlEvent();

  @override
  List<Object?> get props => [];
}

final class OnInitEvent extends ShowUrlEvent {
  const OnInitEvent();
}

final class OnSearchQueryChanged extends ShowUrlEvent {
  const OnSearchQueryChanged();
}

final class OnViewModeChanged extends ShowUrlEvent {
  const OnViewModeChanged(this.viewMode);

  final LinkViewMode viewMode;

  @override
  List<Object?> get props => [viewMode];
}

final class OnSortOptionChanged extends ShowUrlEvent {
  const OnSortOptionChanged(this.sortOption);

  final LinkSortOption sortOption;

  @override
  List<Object?> get props => [sortOption];
}

final class OnTagClicked extends ShowUrlEvent {
  const OnTagClicked(this.tagId);

  final int? tagId;

  @override
  List<Object?> get props => [tagId];
}
