import 'package:equatable/equatable.dart';

sealed class PrivacyPolicyEvent extends Equatable {
  const PrivacyPolicyEvent();

  @override
  List<Object?> get props => [];
}

/// Checks whether the user has opened the current privacy policy.
final class OnInitEvent extends PrivacyPolicyEvent {
  const OnInitEvent();
}

final class OnVisitClicked extends PrivacyPolicyEvent {
  const OnVisitClicked();
}

final class OnActionHandled extends PrivacyPolicyEvent {
  const OnActionHandled();
}
