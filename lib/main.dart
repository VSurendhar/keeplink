import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:get_it/get_it.dart';
import 'package:keep_links/app/app.dart';
import 'package:keep_links/app/app_bloc_observer.dart';
import 'package:keep_links/core/utils/build_config.dart';
import 'package:keep_links/core/data/database/url_store.dart';
import 'package:keep_links/core/data/files/downloads_storage.dart';
import 'package:keep_links/core/di/injection.dart';
import 'package:keep_links/features/logger/logger.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (kDebugMode) {
    BuildConfig.isDevelopmentBuild = true;
  } else {
    BuildConfig.isDevelopmentBuild = false;
  }

  if (BuildConfig.isDeveloperOrDebug) {
    Bloc.observer = const AppBlocObserver();
  }

  await bootstrap();

  runApp(const App());

  // Not awaited, so file work doesn't delay the first frame.
  unawaited(createExportFolder());
}

/// A failure is only logged; export creates the folder again.
Future<void> createExportFolder() async {
  try {
    final downloadsStorage = GetIt.instance.get<DownloadsStorage>();
    if (!downloadsStorage.isSupported) return;
    await downloadsStorage.createExportFolder();
  } catch (e, st) {
    logError(
      'Failed to create the export folder',
      e,
      stackTrace: st,
      isShowToastInDebug: true,
    );
  }
}

Future<void> bootstrap() async {
  // Errors show a toast only in debug builds, so users never see raw error
  // text such as overflow messages.
  FlutterError.onError = (details) {
    logError(
      details.exceptionAsString(),
      details,
      stackTrace: details.stack,
      isShowToastInDebug: true,
    );
  };

  PlatformDispatcher.instance.onError = (error, stack) {
    logError(
      error.toString(),
      error,
      stackTrace: stack,
      isShowToastInDebug: true,
    );
    return true;
  };

  await configureDependencies();
  await seedDbWithDefaults();
}

/// Seeding failures are logged, not rethrown, so `runApp` still runs.
Future<void> seedDbWithDefaults() async {
  try {
    final urlStore = GetIt.instance.get<UrlStore>();
    await urlStore.seedDefaultFolderIfNotExist();
    await urlStore.seedDefaultTagsIfNotExist();
  } catch (e, st) {
    logError(
      'Failed to seed default folders/tags',
      e,
      stackTrace: st,
      isShowToastInDebug: true,
    );
  }
}
