import 'package:equatable/equatable.dart';
import 'package:keep_links/features/privacy_policy/bloc/privacy_policy_action.dart';

export 'package:keep_links/features/privacy_policy/bloc/privacy_policy_action.dart';

final class PrivacyPolicyState extends Equatable {
  const PrivacyPolicyState({this.action});

  final PrivacyPolicyAction? action;

  PrivacyPolicyState copyWith({
    PrivacyPolicyAction? action,
    bool clearAction = false,
  }) {
    return PrivacyPolicyState(
      action: clearAction ? null : (action ?? this.action),
    );
  }

  @override
  List<Object?> get props => [action];

  @override
  String toString() {
    return 'PrivacyPolicyState{action: $action}';
  }
}
