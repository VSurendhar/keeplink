import 'package:bloc/bloc.dart';
import 'package:flutter/services.dart';
import 'package:keep_links/core/data/database/exception/duplicate_title_exception.dart';
import 'package:keep_links/core/data/database/exception/duplicate_url_exception.dart';
import 'package:keep_links/core/data/database/url_store.dart';
import 'package:keep_links/core/data/files/downloads_storage.dart';
import 'package:keep_links/features/logger/logger.dart';
import 'package:keep_links/features/settings/bloc/app_settings_event.dart';
import 'package:keep_links/features/settings/bloc/app_settings_state.dart';
import 'package:keep_links/features/settings/exception/corrupted_backup_exception.dart';
import 'package:keep_links/features/settings/service/backup_export_service.dart';
import 'package:keep_links/features/settings/service/backup_import_service.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class AppSettingsBloc extends Bloc<AppSettingsEvent, AppSettingsState> {
  AppSettingsBloc({
    required UrlStore Function() urlStoreProvider,
    required BackupExportService backupExportService,
    required BackupImportService backupImportService,
    required DownloadsStorage downloadsStorage,
  }) : _urlStoreProvider = urlStoreProvider,
       _backupExportService = backupExportService,
       _backupImportService = backupImportService,
       _downloadsStorage = downloadsStorage,
       super(const AppSettingsState()) {
    on<ShowEraseDialogRequested>(_onShowEraseDialogRequested);
    on<EraseAllRequested>(_onEraseAllRequested);
    on<ShowExportDialogRequested>(_onShowExportDialogRequested);
    on<ExportRequested>(_onExportRequested);
    on<ImportRequested>(_onImportRequested);
    on<AppVersionRequested>(_onAppVersionRequested);
    on<OpenLinkRequested>(_onOpenLinkRequested);
    on<ActionHandled>(_onActionHandled);
  }

  final BackupExportService _backupExportService;
  final BackupImportService _backupImportService;
  final DownloadsStorage _downloadsStorage;

  /// On every use so a mock/real switch in Developer Options is
  /// picked up even though this BLoC outlives the switch (IndexedStack).
  final UrlStore Function() _urlStoreProvider;

  void _onShowEraseDialogRequested(
    ShowEraseDialogRequested event,
    Emitter<AppSettingsState> emit,
  ) {
    if (state.isBusy) return;
    emit(state.copyWith(action: const ShowEraseDialog()));
  }

  Future<void> _onEraseAllRequested(
    EraseAllRequested event,
    Emitter<AppSettingsState> emit,
  ) async {
    if (state.isBusy) return;
    emit(state.copyWith(isErasing: true));

    try {
      final urlStore = _urlStoreProvider();
      await urlStore.clearAll();
      await urlStore.seedDefaultFolderIfNotExist();
      await urlStore.seedDefaultTagsIfNotExist();
      emit(state.copyWith(action: const ShowToast('Data Erased')));
    } catch (e, st) {
      logError('Failed to erase all data', e, stackTrace: st);
      emit(state.copyWith(action: const ShowToast('Error While Erasing Data')));
    } finally {
      emit(state.copyWith(isErasing: false));
    }
  }

  void _onShowExportDialogRequested(
    ShowExportDialogRequested event,
    Emitter<AppSettingsState> emit,
  ) {
    if (state.isBusy) return;
    emit(state.copyWith(action: const ShowExportDialog()));
  }

  Future<void> _onExportRequested(
    ExportRequested event,
    Emitter<AppSettingsState> emit,
  ) async {
    if (state.isBusy) return;
    emit(state.copyWith(backupStatus: AppSettingsBackupStatus.exporting));

    var message = 'Export done';
    try {
      await _backupExportService.export(_urlStoreProvider());
    } catch (e, st) {
      logError('Failed to export data', e, stackTrace: st);
      message = _exportFailureMessage(e);
    }
    _finishBackup(emit, message);
  }

  Future<void> _onImportRequested(
    ImportRequested event,
    Emitter<AppSettingsState> emit,
  ) async {
    if (state.isBusy) return;
    emit(state.copyWith(backupStatus: AppSettingsBackupStatus.pickingFile));

    try {
      final path = await _downloadsStorage.pickZip();
      if (path == null) {
        emit(state.copyWith(backupStatus: AppSettingsBackupStatus.idle));
        return;
      }
      emit(state.copyWith(backupStatus: AppSettingsBackupStatus.importing));
      await _backupImportService.import(_urlStoreProvider(), path);
      _finishBackup(emit, 'Import done');
    } catch (e, st) {
      logError('Failed to import data', e, stackTrace: st);
      _finishBackup(emit, _importFailureMessage(e));
    }
  }

  void _finishBackup(Emitter<AppSettingsState> emit, String message) {
    emit(
      state.copyWith(
        backupStatus: AppSettingsBackupStatus.idle,
        action: ShowToast(message),
      ),
    );
  }

  String _exportFailureMessage(Object error) => switch (error) {
    PlatformException(code: DownloadsStorage.permissionDeniedCode) =>
      'Allow storage access in Settings to export.',
    _ => 'Error, something went wrong while exporting.',
  };

  String _importFailureMessage(Object error) => switch (error) {
    CorruptedBackupException() => 'Error, the file is corrupted.',
    DuplicateUrlException() => 'Duplicate link found',
    DuplicateTitleException() => 'Duplicate title found',
    _ => 'Error, something went wrong while importing.',
  };

  Future<void> _onAppVersionRequested(
    AppVersionRequested event,
    Emitter<AppSettingsState> emit,
  ) async {
    try {
      final info = await PackageInfo.fromPlatform();
      emit(state.copyWith(appVersion: info.version));
    } catch (e, st) {
      logError('Failed to read the app version', e, stackTrace: st);
    }
  }

  Future<void> _onOpenLinkRequested(
    OpenLinkRequested event,
    Emitter<AppSettingsState> emit,
  ) async {
    try {
      final isOpened = await launchUrl(
        Uri.parse(event.url),
        mode: LaunchMode.externalApplication,
      );
      if (!isOpened) throw StateError('No app could open ${event.url}');
    } catch (e, st) {
      logError('Failed to open ${event.url}', e, stackTrace: st);
      emit(state.copyWith(action: const ShowToast('Could not open the link')));
    }
  }

  void _onActionHandled(ActionHandled event, Emitter<AppSettingsState> emit) {
    emit(state.copyWith(clearAction: true));
  }
}
