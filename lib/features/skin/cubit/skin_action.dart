import 'package:equatable/equatable.dart';

sealed class SkinAction extends Equatable {
  const SkinAction();

  @override
  List<Object?> get props => [];
}

final class ShowToast extends SkinAction {
  const ShowToast(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
