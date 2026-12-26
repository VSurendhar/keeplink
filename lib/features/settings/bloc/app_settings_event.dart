import 'package:equatable/equatable.dart';

sealed class AppSettingsEvent extends Equatable {
  const AppSettingsEvent();

  @override
  List<Object?> get props => [];
}

/// Triggered when the user requests to open erase confirmation dialog.
final class ShowEraseDialogRequested extends AppSettingsEvent {
  const ShowEraseDialogRequested();
}

/// Triggered when the user requests to erase all data.
final class EraseAllRequested extends AppSettingsEvent {
  const EraseAllRequested();
}

/// Triggered when the user taps Export.
final class ShowExportDialogRequested extends AppSettingsEvent {
  const ShowExportDialogRequested();
}

/// Triggered when the user confirms the export.
final class ExportRequested extends AppSettingsEvent {
  const ExportRequested();
}

/// Triggered when the user taps Import.
final class ImportRequested extends AppSettingsEvent {
  const ImportRequested();
}

/// Triggered when the page opens, to show which version this is.
final class AppVersionRequested extends AppSettingsEvent {
  const AppVersionRequested();
}

/// Triggered when the user taps a card that leads outside the app.
final class OpenLinkRequested extends AppSettingsEvent {
  const OpenLinkRequested(this.url);

  final String url;

  @override
  List<Object?> get props => [url];
}

/// Triggered when a one-shot UI action has been consumed/handled by the view.
final class ActionHandled extends AppSettingsEvent {
  const ActionHandled();
}
