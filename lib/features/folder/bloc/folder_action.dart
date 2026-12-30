import 'package:equatable/equatable.dart';

sealed class FolderAction extends Equatable {
  const FolderAction();

  @override
  List<Object?> get props => [];
}

final class ShowCreateFolderSheet extends FolderAction {
  const ShowCreateFolderSheet();
}
