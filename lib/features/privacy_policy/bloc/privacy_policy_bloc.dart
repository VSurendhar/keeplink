import 'package:bloc/bloc.dart';
import 'package:keep_links/core/utils/constants.dart';
import 'package:keep_links/features/logger/logger.dart';
import 'package:keep_links/features/privacy_policy/bloc/privacy_policy_event.dart';
import 'package:keep_links/features/privacy_policy/bloc/privacy_policy_state.dart';
import 'package:keep_links/features/settings/service/app_settings_service.dart';
import 'package:url_launcher/url_launcher.dart';

class PrivacyPolicyBloc extends Bloc<PrivacyPolicyEvent, PrivacyPolicyState> {
  PrivacyPolicyBloc({required AppSettingsService appSettingsService})
    : _appSettingsService = appSettingsService,
      super(const PrivacyPolicyState()) {
    on<OnInitEvent>(_onInit);
    on<OnVisitClicked>(_onVisitClicked);
    on<OnSheetDismissed>(_onSheetDismissed);
    on<OnActionHandled>(_onActionHandled);
  }

  final AppSettingsService _appSettingsService;

  void _onInit(OnInitEvent event, Emitter<PrivacyPolicyState> emit) {
    try {
      // Nothing is saved on the first launch, so the sheet shows then too.
      if (_appSettingsService.seenPrivacyPolicyVersion ==
          kPrivacyPolicyVersion) {
        return;
      }
      emit(state.copyWith(action: const ShowPrivacyPolicySheet()));
    } catch (e, st) {
      logError('Failed to check the privacy policy version', e, stackTrace: st);
    }
  }

  /// Opens the policy in the browser, then remembers its version. A policy
  /// that couldn't be opened stays unseen.
  Future<void> _onVisitClicked(
    OnVisitClicked event,
    Emitter<PrivacyPolicyState> emit,
  ) async {
    try {
      final isOpened = await launchUrl(
        Uri.parse(kPrivacyPolicyUrl),
        mode: LaunchMode.externalApplication,
      );
      if (!isOpened) {
        throw StateError('No app could open $kPrivacyPolicyUrl');
      }
    } catch (e, st) {
      logError('Failed to open the privacy policy', e, stackTrace: st);
      emit(
        state.copyWith(
          action: const ShowToast('Could not open the privacy policy'),
        ),
      );
      return;
    }
    await _saveSeenVersion();
  }

  /// The sheet was closed without tapping "Visit" (back, swipe or tap outside).
  /// The user has been told about the change, so the version counts as seen.
  Future<void> _onSheetDismissed(
    OnSheetDismissed event,
    Emitter<PrivacyPolicyState> emit,
  ) => _saveSeenVersion();

  Future<void> _saveSeenVersion() async {
    try {
      await _appSettingsService.saveSeenPrivacyPolicyVersion(
        kPrivacyPolicyVersion,
      );
    } catch (e, st) {
      logError('Failed to save the privacy policy version', e, stackTrace: st);
    }
  }

  void _onActionHandled(
    OnActionHandled event,
    Emitter<PrivacyPolicyState> emit,
  ) {
    emit(state.copyWith(clearAction: true));
  }
}
