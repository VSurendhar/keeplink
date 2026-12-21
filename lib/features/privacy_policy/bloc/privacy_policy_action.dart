import 'package:equatable/equatable.dart';

sealed class PrivacyPolicyAction extends Equatable {
  const PrivacyPolicyAction();

  @override
  List<Object?> get props => [];
}

final class ShowPrivacyPolicySheet extends PrivacyPolicyAction {
  const ShowPrivacyPolicySheet();
}

final class ShowToast extends PrivacyPolicyAction {
  const ShowToast(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
