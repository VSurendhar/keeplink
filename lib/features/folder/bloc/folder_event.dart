import 'package:equatable/equatable.dart';

sealed class FolderEvent extends Equatable {
  const FolderEvent();

  @override
  List<Object?> get props => [];
}

final class OnInitEvent extends FolderEvent {
  const OnInitEvent();
}

final class OnRefreshClicked extends FolderEvent {
  const OnRefreshClicked();
}

final class OnCreateFolderClicked extends FolderEvent {
  const OnCreateFolderClicked();
}

final class OnActionHandled extends FolderEvent {
  const OnActionHandled();
}
