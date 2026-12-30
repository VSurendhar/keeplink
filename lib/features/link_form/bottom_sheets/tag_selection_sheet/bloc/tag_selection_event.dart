import 'package:equatable/equatable.dart';
import 'package:keep_links/core/data/database/entity/tag.dart';

sealed class TagSelectionEvent extends Equatable {
  const TagSelectionEvent();

  @override
  List<Object?> get props => [];
}

final class OnTagInit extends TagSelectionEvent {
  const OnTagInit();
}

final class OnTagToggled extends TagSelectionEvent {
  const OnTagToggled(this.tag);

  final Tag tag;

  @override
  List<Object?> get props => [tag.id, tag.tagName];
}

final class OnTagRemove extends TagSelectionEvent {
  const OnTagRemove(this.tag);

  final Tag tag;

  @override
  List<Object?> get props => [tag.id, tag.tagName];
}

final class OnClearAllRequested extends TagSelectionEvent {
  const OnClearAllRequested();
}

final class OnToggleCreateMode extends TagSelectionEvent {
  const OnToggleCreateMode();
}

final class OnSaveTagClicked extends TagSelectionEvent {
  const OnSaveTagClicked();
}

final class OnDeleteTagClicked extends TagSelectionEvent {
  const OnDeleteTagClicked(this.tag);

  final Tag tag;

  @override
  List<Object?> get props => [tag.id, tag.tagName];
}

final class OnActionHandled extends TagSelectionEvent {
  const OnActionHandled();
}
