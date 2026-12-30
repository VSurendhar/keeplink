import 'package:equatable/equatable.dart';

sealed class AppSettingsEvent extends Equatable {
  const AppSettingsEvent();

  @override
  List<Object?> get props => [];
}

final class ShowEraseDialogRequested extends AppSettingsEvent {
  const ShowEraseDialogRequested();
}

final class EraseAllRequested extends AppSettingsEvent {
  const EraseAllRequested();
}

final class ShowExportDialogRequested extends AppSettingsEvent {
  const ShowExportDialogRequested();
}

final class ExportRequested extends AppSettingsEvent {
  const ExportRequested();
}

final class ImportRequested extends AppSettingsEvent {
  const ImportRequested();
}

final class AppVersionRequested extends AppSettingsEvent {
  const AppVersionRequested();
}

final class OpenLinkRequested extends AppSettingsEvent {
  const OpenLinkRequested(this.url);

  final String url;

  @override
  List<Object?> get props => [url];
}

final class ActionHandled extends AppSettingsEvent {
  const ActionHandled();
}
