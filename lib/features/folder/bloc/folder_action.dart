import 'package:equatable/equatable.dart';

sealed class FolderAction extends Equatable {
  const FolderAction();

  @override
  List<Object?> get props => [];
}

/// Triggered when the view should open the create folder bottom sheet.
final class ShowCreateFolderSheet extends FolderAction {
  const ShowCreateFolderSheet();
}
