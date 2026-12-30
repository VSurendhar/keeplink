import 'package:equatable/equatable.dart';

sealed class CreateFolderAction extends Equatable {
  const CreateFolderAction();

  @override
  List<Object?> get props => [];
}

final class ShowToast extends CreateFolderAction {
  const ShowToast(this.message);

  final String message;

  @override
  List<Object?> get props => [message];

  @override
  String toString() {
    return 'ShowToast{message: $message}';
  }
}

final class CloseWithMessage extends CreateFolderAction {
  const CloseWithMessage(this.message);

  final String message;

  @override
  List<Object?> get props => [message];

  @override
  String toString() {
    return 'CloseWithMessage{message: $message}';
  }
}
