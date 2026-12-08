import 'package:equatable/equatable.dart';
import 'package:keep_links/features/settings/bloc/app_settings_action.dart';

export 'package:keep_links/features/settings/bloc/app_settings_action.dart';

final class AppSettingsState extends Equatable {
  const AppSettingsState({this.action});

  final AppSettingsAction? action;

  AppSettingsState copyWith({
    AppSettingsAction? action,
    bool clearAction = false,
  }) {
    return AppSettingsState(
      action: clearAction ? null : (action ?? this.action),
    );
  }

  @override
  List<Object?> get props => [action];

  @override
  String toString() {
    return 'AppSettingsState{action: $action}';
  }
}
