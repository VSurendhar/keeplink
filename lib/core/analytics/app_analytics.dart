import 'package:injectable/injectable.dart';
import 'package:keep_links/core/analytics/analytics.dart';
import 'package:keep_links/core/analytics/firebase_analytics.dart';
import 'package:keep_links/core/analytics/mixpanel_analytics.dart';
import 'package:keep_links/features/logger/logger.dart';

/// Each client runs in its own `try/catch`, so one failing client never stops
/// the others.
@lazySingleton
class AppAnalytics {
  final List<Analytics> _analyticsList = [
    MixPanelAnalytics(),
    FirebaseAnalytics(),
  ];

  Future<void> init() async {
    for (final analytics in _analyticsList) {
      try {
        await analytics.init();
      } catch (e, st) {
        logError(
          'Failed to initialize ${analytics.runtimeType}',
          e,
          stackTrace: st,
          isShowToastInDebug: true,
        );
      }
    }
  }

  void flush() {
    for (final analytics in _analyticsList) {
      try {
        analytics.flush();
      } catch (e, st) {
        logError('${analytics.runtimeType} failed to flush', e, stackTrace: st);
      }
    }
  }

  Future<void> trackEvent({
    required String eventName,
    Map<String, String> properties = const {},
  }) async {
    for (final analytics in _analyticsList) {
      try {
        await analytics.trackEvent(
          eventName: eventName,
          properties: properties,
        );
      } catch (e, st) {
        logError(
          '${analytics.runtimeType} failed to track "$eventName"',
          e,
          stackTrace: st,
        );
      }
    }
  }

  Future<void> onTestAnalyticsClicked() async {
    await trackEvent(
      eventName: 'clicked_test_analytics',
      properties: {'param1': 'value1', 'param2': 'value2'},
    );
    flush();
  }
}
