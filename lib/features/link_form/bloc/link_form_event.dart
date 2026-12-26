import 'package:keep_links/features/theme/keep_links_colors.dart';
import 'package:equatable/equatable.dart';
import 'package:image_picker/image_picker.dart';
import 'package:keep_links/core/data/database/entity/folder.dart';
import 'package:keep_links/core/data/database/entity/tag.dart';

sealed class LinkFormEvent extends Equatable {
  const LinkFormEvent();

  @override
  List<Object?> get props => [];
}

/// Triggered when the page opens: loads the default folder with its id when
/// adding, or the edited link's folder and tags when editing. Also sent by
/// the Retry button.
final class OnInitEvent extends LinkFormEvent {
  const OnInitEvent();
}

/// Triggered when the link name input changes.
final class OnNameChanged extends LinkFormEvent {
  const OnNameChanged(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}

/// Triggered when the URL input is entered or changed.
final class OnUrlChanged extends LinkFormEvent {
  const OnUrlChanged(this.url);

  final String url;

  @override
  List<Object?> get props => [url];
}

/// Triggered when the user requests to open the folder selection bottom sheet.
final class OnShowFolderSheetRequested extends LinkFormEvent {
  const OnShowFolderSheetRequested();
}

/// Triggered when the user requests to open the tag selection bottom sheet.
final class OnShowTagSheetRequested extends LinkFormEvent {
  const OnShowTagSheetRequested();
}

/// Triggered when a folder is selected from the folder bottom sheet.
final class OnFolderSelected extends LinkFormEvent {
  const OnFolderSelected({required this.folder});

  final Folder folder;

  @override
  List<Object?> get props => [folder.id];
}

/// Triggered when tags are selected from the tag selection bottom sheet.
final class OnTagsSelected extends LinkFormEvent {
  const OnTagsSelected(this.tags);

  final List<Tag> tags;

  @override
  List<Object?> get props => [tags.map((tag) => tag.id)];
}

/// Triggered when a tag chip is removed from the screen.
final class OnTagRemoved extends LinkFormEvent {
  const OnTagRemoved(this.tag);

  final Tag tag;

  @override
  List<Object?> get props => [tag];
}

/// Triggered when the preview image box is tapped, to open the image source
/// bottom sheet.
final class OnShowPreviewImageSourceSheetRequested extends LinkFormEvent {
  const OnShowPreviewImageSourceSheetRequested();
}

/// Triggered when an image [source] (gallery or camera) is chosen for the
/// preview image. The image cropper is painted with [colors].
final class OnPickPreviewImageRequested extends LinkFormEvent {
  const OnPickPreviewImageRequested(this.source, this.colors);

  final ImageSource source;
  final KeepLinksColors colors;

  @override
  List<Object?> get props => [source, colors];
}

/// Triggered when the Save button is clicked.
final class OnSaveClicked extends LinkFormEvent {
  const OnSaveClicked();
}

/// Triggered when a one-shot UI action has been consumed by the view.
final class OnActionHandled extends LinkFormEvent {
  const OnActionHandled();
}

/// Triggered when the trash icon is clicked while editing a saved link.
final class OnMoveToTrashClicked extends LinkFormEvent {
  const OnMoveToTrashClicked();
}
