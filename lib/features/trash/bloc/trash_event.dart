import 'package:equatable/equatable.dart';

sealed class TrashEvent extends Equatable {
  const TrashEvent();

  @override
  List<Object?> get props => [];
}

final class OnInitEvent extends TrashEvent {
  const OnInitEvent();
}

final class OnSearchQueryChanged extends TrashEvent {
  const OnSearchQueryChanged();
}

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

final class OnDeleteClicked extends TrashEvent {
  const OnDeleteClicked({required this.urlId});

  final int urlId;

  @override
  List<Object?> get props => [urlId];

  @override
  String toString() {
    return 'OnDeleteConfirmed{urlId: $urlId}';
  }
}

final class OnRestoreAllClicked extends TrashEvent {
  const OnRestoreAllClicked();
}

final class OnDeleteAllConfirmed extends TrashEvent {
  const OnDeleteAllConfirmed();
}

final class OnActionHandled extends TrashEvent {
  const OnActionHandled();
}
