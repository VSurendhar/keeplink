import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:keep_links/core/data/hive/models/app_settings.dart';
import 'package:keep_links/features/logger/logger.dart';
import 'package:keep_links/features/settings/service/app_settings_service.dart';
import 'package:keep_links/features/skin/cubit/skin_state.dart';
import 'package:keep_links/features/skin/service/launcher_skin_service.dart';

/// Owns the selected skin, which the app builds its theme from.
class SkinCubit extends Cubit<SkinState> {
  SkinCubit({
    required AppSettingsService appSettingsService,
    required LauncherSkinService launcherSkinService,
  }) : _appSettingsService = appSettingsService,
       _launcherSkinService = launcherSkinService,
       super(SkinState(skin: appSettingsService.appSkin)) {
    // Covers a skin saved before the icon and splash screen followed it.
    unawaited(_applyLauncherSkin(state.skin));
  }

  final AppSettingsService _appSettingsService;
  final LauncherSkinService _launcherSkinService;

  Future<void> selectSkin(AppSkin skin) async {
    if (skin == state.skin) return;
    try {
      await _appSettingsService.saveAppSkin(skin);
      emit(state.copyWith(skin: skin));
      await _applyLauncherSkin(skin);
    } catch (e, st) {
      logError('Failed to save the skin', e, stackTrace: st);
      emit(
        state.copyWith(action: const ShowToast('Could not change the skin')),
      );
    }
  }

  /// A failure is only logged; the next launch tries again.
  Future<void> _applyLauncherSkin(AppSkin skin) async {
    try {
      await _launcherSkinService.setSkin(skin);
    } catch (e, st) {
      logError('Failed to set the app icon and splash color', e, stackTrace: st);
    }
  }

  void onActionHandled() => emit(state.copyWith(clearAction: true));
}
