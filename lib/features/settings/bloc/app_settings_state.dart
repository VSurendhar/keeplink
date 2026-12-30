import 'package:equatable/equatable.dart';
import 'package:keep_links/features/settings/bloc/app_settings_action.dart';

export 'package:keep_links/features/settings/bloc/app_settings_action.dart';

enum AppSettingsBackupStatus { idle, exporting, pickingFile, importing }

final class AppSettingsState extends Equatable {
  const AppSettingsState({
    this.action,
    this.appVersion,
    this.backupStatus = AppSettingsBackupStatus.idle,
    this.isErasing = false,
  });

  final AppSettingsAction? action;

  final String? appVersion;
  final AppSettingsBackupStatus backupStatus;

  final bool isErasing;

  bool get isBusy => isErasing || backupStatus != AppSettingsBackupStatus.idle;

  AppSettingsState copyWith({
    AppSettingsAction? action,
    bool clearAction = false,
    String? appVersion,
    AppSettingsBackupStatus? backupStatus,
    bool? isErasing,
  }) {
    return AppSettingsState(
      action: clearAction ? null : (action ?? this.action),
      appVersion: appVersion ?? this.appVersion,
      backupStatus: backupStatus ?? this.backupStatus,
      isErasing: isErasing ?? this.isErasing,
    );
  }

  @override
  List<Object?> get props => [action, appVersion, backupStatus, isErasing];

  @override
  String toString() {
    return 'AppSettingsState{action: $action, appVersion: $appVersion, '
        'backupStatus: $backupStatus, '
        'isErasing: $isErasing}';
  }
}
