import 'package:equatable/equatable.dart';

sealed class TrashAction extends Equatable {
  const TrashAction();

  @override
  List<Object?> get props => [];
}

final class ShowToast extends TrashAction {
  const ShowToast(this.message);

  final String message;

  @override
  List<Object?> get props => [message];

  @override
  String toString() {
    return 'ShowToast{message: $message}';
  }
}
