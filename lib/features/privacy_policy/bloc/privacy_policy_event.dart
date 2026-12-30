import 'package:equatable/equatable.dart';

sealed class PrivacyPolicyEvent extends Equatable {
  const PrivacyPolicyEvent();

  @override
  List<Object?> get props => [];
}

final class OnInitEvent extends PrivacyPolicyEvent {
  const OnInitEvent();
}

final class OnVisitClicked extends PrivacyPolicyEvent {
  const OnVisitClicked();
}

final class OnSheetDismissed extends PrivacyPolicyEvent {
  const OnSheetDismissed();
}

final class OnActionHandled extends PrivacyPolicyEvent {
  const OnActionHandled();
}
