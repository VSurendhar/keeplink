import 'package:equatable/equatable.dart';

sealed class LinkFormAction extends Equatable {
  const LinkFormAction();

  @override
  List<Object?> get props => [];
}

final class ShowFolderSelectionSheetAction extends LinkFormAction {
  const ShowFolderSelectionSheetAction();
}

final class ShowTagSelectionSheetAction extends LinkFormAction {
  const ShowTagSelectionSheetAction();
}

final class ShowPreviewImageSourceSheetAction extends LinkFormAction {
  const ShowPreviewImageSourceSheetAction();
}

final class ShowToast extends LinkFormAction {
  const ShowToast(this.message);

  final String message;

  @override
  List<Object?> get props => [message];

  @override
  String toString() {
    return 'ShowToast{message: $message}';
  }
}

final class CloseWithMessage extends LinkFormAction {
  const CloseWithMessage(this.message);

  final String message;

  @override
  List<Object?> get props => [message];

  @override
  String toString() {
    return 'CloseWithMessage{message: $message}';
  }
}
