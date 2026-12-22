import 'package:equatable/equatable.dart';

sealed class AppSettingsAction extends Equatable {
  const AppSettingsAction();

  @override
  List<Object?> get props => [];
}

final class ShowEraseDialog extends AppSettingsAction {
  const ShowEraseDialog();
}

final class ShowExportDialog extends AppSettingsAction {
  const ShowExportDialog();
}

final class ShowToast extends AppSettingsAction {
  const ShowToast(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
