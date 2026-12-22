import 'package:equatable/equatable.dart';
import 'package:keep_links/features/settings/bloc/app_settings_action.dart';

export 'package:keep_links/features/settings/bloc/app_settings_action.dart';

/// The backup work in progress. Only one runs at a time.
enum AppSettingsBackupStatus { idle, exporting, pickingFile, importing }

final class AppSettingsState extends Equatable {
  const AppSettingsState({
    this.action,
    this.backupStatus = AppSettingsBackupStatus.idle,
    this.isErasing = false,
  });

  final AppSettingsAction? action;
  final AppSettingsBackupStatus backupStatus;

  final bool isErasing;

  /// Erasing, exporting and importing can't run at the same time.
  bool get isBusy =>
      isErasing || backupStatus != AppSettingsBackupStatus.idle;

  AppSettingsState copyWith({
    AppSettingsAction? action,
    bool clearAction = false,
    AppSettingsBackupStatus? backupStatus,
    bool? isErasing,
  }) {
    return AppSettingsState(
      action: clearAction ? null : (action ?? this.action),
      backupStatus: backupStatus ?? this.backupStatus,
      isErasing: isErasing ?? this.isErasing,
    );
  }

  @override
  List<Object?> get props => [action, backupStatus, isErasing];

  @override
  String toString() {
    return 'AppSettingsState{action: $action, backupStatus: $backupStatus, '
        'isErasing: $isErasing}';
  }
}
