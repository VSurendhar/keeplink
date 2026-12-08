import 'package:bloc/bloc.dart';
import 'package:keep_links/core/data/database/url_store.dart';
import 'package:keep_links/features/logger/logger.dart';
import 'package:keep_links/features/settings/bloc/app_settings_event.dart';
import 'package:keep_links/features/settings/bloc/app_settings_state.dart';

class AppSettingsBloc extends Bloc<AppSettingsEvent, AppSettingsState> {
  AppSettingsBloc({required UrlStore Function() urlStoreProvider})
    : _urlStoreProvider = urlStoreProvider,
      super(const AppSettingsState()) {
    on<ShowEraseDialogRequested>(_onShowEraseDialogRequested);
    on<EraseAllRequested>(_onEraseAllRequested);
    on<ActionHandled>(_onActionHandled);
  }

  /// On every use so a mock/real switch in Developer Options is
  /// picked up even though this BLoC outlives the switch (IndexedStack).
  final UrlStore Function() _urlStoreProvider;

  void _onShowEraseDialogRequested(
    ShowEraseDialogRequested event,
    Emitter<AppSettingsState> emit,
  ) {
    emit(state.copyWith(action: const ShowEraseDialog()));
  }

  Future<void> _onEraseAllRequested(
    EraseAllRequested event,
    Emitter<AppSettingsState> emit,
  ) async {
    try {
      final urlStore = _urlStoreProvider();
      await urlStore.clearAll();
      await urlStore.seedDefaultFolderIfNotExist();
      await urlStore.seedDefaultTagsIfNotExist();
      emit(state.copyWith(action: const ShowToast('Data Erased')));
    } catch (e, st) {
      logError('Failed to erase all data', e, stackTrace: st);
      emit(state.copyWith(action: const ShowToast('Error While Erasing Data')));
    }
  }

  void _onActionHandled(ActionHandled event, Emitter<AppSettingsState> emit) {
    emit(state.copyWith(clearAction: true));
  }
}
