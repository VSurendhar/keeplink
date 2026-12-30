import 'package:equatable/equatable.dart';

sealed class CreateFolderEvent extends Equatable {
  const CreateFolderEvent();

  @override
  List<Object?> get props => [];
}

final class OnNameChanged extends CreateFolderEvent {
  const OnNameChanged(this.name);

  final String name;

  @override
  List<Object?> get props => [name];
}

final class OnCreateClicked extends CreateFolderEvent {
  const OnCreateClicked();
}

final class OnActionHandled extends CreateFolderEvent {
  const OnActionHandled();
}
