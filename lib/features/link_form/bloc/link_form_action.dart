import 'package:equatable/equatable.dart';

sealed class LinkFormAction extends Equatable {
  const LinkFormAction();

  @override
  List<Object?> get props => [];
}

/// Triggered when the view should open the Folder Selection bottom sheet.
final class ShowFolderSelectionSheetAction extends LinkFormAction {
  const ShowFolderSelectionSheetAction();
}

/// Triggered when the view should open the Tag Selection bottom sheet.
final class ShowTagSelectionSheetAction extends LinkFormAction {
  const ShowTagSelectionSheetAction();
}

/// Triggered when the view should open the preview image source bottom sheet
/// (gallery or camera).
final class ShowPreviewImageSourceSheetAction extends LinkFormAction {
  const ShowPreviewImageSourceSheetAction();
}

/// Triggered when the view should show a toast with [message].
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

/// Triggered after the link is saved: the view shows [message] as a toast and
/// closes the page.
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
