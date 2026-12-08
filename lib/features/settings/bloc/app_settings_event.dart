import 'package:equatable/equatable.dart';

sealed class AppSettingsEvent extends Equatable {
  const AppSettingsEvent();

  @override
  List<Object?> get props => [];
}

/// Triggered when the user changes the auto-delete trash retention period.
final class TrashRetentionChanged extends AppSettingsEvent {
  const TrashRetentionChanged(this.retentionPeriod);

  final int retentionPeriod;

  @override
  List<Object?> get props => [retentionPeriod];
}

/// Triggered when the user taps Save to persist the draft settings.
final class SaveSettingsRequested extends AppSettingsEvent {
  const SaveSettingsRequested();
}

/// Triggered when the user requests to open erase confirmation dialog.
final class ShowEraseDialogRequested extends AppSettingsEvent {
  const ShowEraseDialogRequested();
}

/// Triggered when the user requests to erase all data.
final class EraseAllRequested extends AppSettingsEvent {
  const EraseAllRequested();
}

/// Triggered when a one-shot UI action has been consumed/handled by the view.
final class ActionHandled extends AppSettingsEvent {
  const ActionHandled();
}
