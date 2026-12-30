import 'package:equatable/equatable.dart';
import 'package:keep_links/core/data/database/entity/folder.dart';

sealed class FolderSelectionEvent extends Equatable {
  const FolderSelectionEvent();

  @override
  List<Object?> get props => [];
}

final class OnInitEvent extends FolderSelectionEvent {
  const OnInitEvent();
}

final class OnToggleCreateMode extends FolderSelectionEvent {
  const OnToggleCreateMode();
}

final class OnSaveFolderClicked extends FolderSelectionEvent {
  const OnSaveFolderClicked();
}

final class OnDeleteFolderClicked extends FolderSelectionEvent {
  const OnDeleteFolderClicked(this.folder);

  final Folder folder;

  @override
  List<Object?> get props => [folder.id, folder.folderName];
}

final class OnActionHandled extends FolderSelectionEvent {
  const OnActionHandled();
}
