import 'package:equatable/equatable.dart';

sealed class TrashEvent extends Equatable {
  const TrashEvent();

  @override
  List<Object?> get props => [];
}

/// Triggered when the page opens, or Retry is tapped, to load the trash.
final class OnInitEvent extends TrashEvent {
  const OnInitEvent();
}

/// Triggered when the search text changes. The text is read from
/// `TrashBloc.searchController`.
final class OnSearchQueryChanged extends TrashEvent {
  const OnSearchQueryChanged();
}

/// Triggered when the restore icon of the trashed URL [urlId] is tapped.
final class OnRestoreClicked extends TrashEvent {
  const OnRestoreClicked({required this.urlId});

  final int urlId;

  @override
  List<Object?> get props => [urlId];

  @override
  String toString() {
    return 'OnRestoreClicked{urlId: $urlId}';
  }
}

/// Triggered when the user confirms permanently deleting the trashed URL
/// [urlId].
final class OnDeleteConfirmed extends TrashEvent {
  const OnDeleteConfirmed({required this.urlId});

  final int urlId;

  @override
  List<Object?> get props => [urlId];

  @override
  String toString() {
    return 'OnDeleteConfirmed{urlId: $urlId}';
  }
}

/// Triggered when the user taps Restore All in the trash menu.
final class OnRestoreAllClicked extends TrashEvent {
  const OnRestoreAllClicked();
}

/// Triggered when the user confirms permanently deleting all trashed URLs.
final class OnDeleteAllConfirmed extends TrashEvent {
  const OnDeleteAllConfirmed();
}

/// Triggered when a one-shot UI action has been consumed by the view.
final class OnActionHandled extends TrashEvent {
  const OnActionHandled();
}
