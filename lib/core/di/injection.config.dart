// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;

import '../../features/settings/service/app_settings_service.dart' as _i732;
import '../../features/settings/service/backup_export_service.dart' as _i816;
import '../../features/settings/service/backup_import_service.dart' as _i702;
import '../../features/skin/service/launcher_skin_service.dart' as _i60;
import '../analytics/app_analytics.dart' as _i1033;
import '../data/database/url_store.dart' as _i994;
import '../data/files/downloads_storage.dart' as _i100;
import '../data/files/preview_image_storage.dart' as _i939;

extension GetItInjectableX on _i174.GetIt {
// initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(
      this,
      environment,
      environmentFilter,
    );
    gh.lazySingleton<_i1033.AppAnalytics>(() => _i1033.AppAnalytics());
    gh.lazySingleton<_i994.UrlStore>(() => _i994.UrlStore());
    gh.lazySingleton<_i100.DownloadsStorage>(() => _i100.DownloadsStorage());
    gh.lazySingleton<_i939.PreviewImageStorage>(
        () => _i939.PreviewImageStorage());
    gh.lazySingleton<_i732.AppSettingsService>(
        () => _i732.AppSettingsService());
    gh.lazySingleton<_i60.LauncherSkinService>(
        () => _i60.LauncherSkinService());
    gh.lazySingleton<_i702.BackupImportService>(
        () => _i702.BackupImportService(gh<_i939.PreviewImageStorage>()));
    gh.lazySingleton<_i816.BackupExportService>(() => _i816.BackupExportService(
          gh<_i939.PreviewImageStorage>(),
          gh<_i100.DownloadsStorage>(),
        ));
    return this;
  }
}
