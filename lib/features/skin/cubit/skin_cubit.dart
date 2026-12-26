import 'package:bloc/bloc.dart';
import 'package:keep_links/core/data/hive/models/app_settings.dart';
import 'package:keep_links/features/logger/logger.dart';
import 'package:keep_links/features/settings/service/app_settings_service.dart';
import 'package:keep_links/features/skin/cubit/skin_state.dart';

/// Owns the selected skin, which the app builds its theme from.
class SkinCubit extends Cubit<SkinState> {
  SkinCubit({required AppSettingsService appSettingsService})
    : _appSettingsService = appSettingsService,
      super(SkinState(skin: appSettingsService.appSkin));

  final AppSettingsService _appSettingsService;

  Future<void> selectSkin(AppSkin skin) async {
    if (skin == state.skin) return;
    try {
      await _appSettingsService.saveAppSkin(skin);
      emit(state.copyWith(skin: skin));
    } catch (e, st) {
      logError('Failed to save the skin', e, stackTrace: st);
      emit(
        state.copyWith(action: const ShowToast('Could not change the skin')),
      );
    }
  }

  void onActionHandled() => emit(state.copyWith(clearAction: true));
}
