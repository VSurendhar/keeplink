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

final class OnInitEvent extends LinkFormEvent {
  const OnInitEvent();
}

final class OnNameChanged extends LinkFormEvent {
  const OnNameChanged(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}

final class OnUrlChanged extends LinkFormEvent {
  const OnUrlChanged(this.url);

  final String url;

  @override
  List<Object?> get props => [url];
}

final class OnShowFolderSheetRequested extends LinkFormEvent {
  const OnShowFolderSheetRequested();
}

final class OnShowTagSheetRequested extends LinkFormEvent {
  const OnShowTagSheetRequested();
}

final class OnFolderSelected extends LinkFormEvent {
  const OnFolderSelected({required this.folder});

  final Folder folder;

  @override
  List<Object?> get props => [folder.id];
}

final class OnTagsSelected extends LinkFormEvent {
  const OnTagsSelected(this.tags);

  final List<Tag> tags;

  @override
  List<Object?> get props => [tags.map((tag) => tag.id)];
}

final class OnTagRemoved extends LinkFormEvent {
  const OnTagRemoved(this.tag);

  final Tag tag;

  @override
  List<Object?> get props => [tag];
}

final class OnShowPreviewImageSourceSheetRequested extends LinkFormEvent {
  const OnShowPreviewImageSourceSheetRequested();
}

final class OnPickPreviewImageRequested extends LinkFormEvent {
  const OnPickPreviewImageRequested(this.source, this.colors);

  final ImageSource source;
  final KeepLinksColors colors;

  @override
  List<Object?> get props => [source, colors];
}

final class OnSaveClicked extends LinkFormEvent {
  const OnSaveClicked();
}

final class OnActionHandled extends LinkFormEvent {
  const OnActionHandled();
}

final class OnMoveToTrashClicked extends LinkFormEvent {
  const OnMoveToTrashClicked();
}
