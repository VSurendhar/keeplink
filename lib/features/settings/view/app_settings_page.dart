import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:keep_links/core/data/database/url_store.dart';
import 'package:keep_links/core/data/files/downloads_storage.dart';
import 'package:keep_links/core/utils/constants.dart';
import 'package:keep_links/features/home/constants/constants.dart';
import 'package:keep_links/features/privacy_policy/bloc/privacy_policy_bloc.dart';
import 'package:keep_links/features/privacy_policy/bloc/privacy_policy_event.dart';
import 'package:keep_links/features/settings/bloc/app_settings_bloc.dart';
import 'package:keep_links/features/settings/bloc/app_settings_event.dart';
import 'package:keep_links/features/settings/bloc/app_settings_state.dart';
import 'package:keep_links/features/settings/service/backup_export_service.dart';
import 'package:keep_links/features/settings/service/backup_import_service.dart';
import 'package:keep_links/features/settings/view/backup_help_page.dart';
import 'package:keep_links/features/settings/view/widgets/backup_card.dart';
import 'package:keep_links/features/settings/view/widgets/erase_all_confirmation_widget.dart';
import 'package:keep_links/features/settings/view/widgets/export_confirmation_widget.dart';
import 'package:keep_links/features/settings/view/widgets/settings_card.dart';
import 'package:keep_links/features/skin/view/widgets/skin_card.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';
import 'package:keep_links/utils/utils.dart';

class AppSettingsPage extends StatelessWidget {
  const AppSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AppSettingsBloc(
        urlStoreProvider: GetIt.instance.get<UrlStore>,
        backupExportService: GetIt.instance.get<BackupExportService>(),
        backupImportService: GetIt.instance.get<BackupImportService>(),
        downloadsStorage: GetIt.instance.get<DownloadsStorage>(),
      )..add(const AppVersionRequested()),
      child: const AppSettingsView(),
    );
  }
}

class AppSettingsView extends StatelessWidget {
  const AppSettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AppSettingsBloc, AppSettingsState>(
      listenWhen: (previous, current) =>
          current.action != null && previous.action != current.action,
      listener: (context, state) {
        final action = state.action;
        if (action == null) return;

        if (action is ShowToast) {
          Utils.showToast(action.message);
        } else if (action is ShowEraseDialog) {
          _showEraseDataConfirmation(context);
        } else if (action is ShowExportDialog) {
          _showExportConfirmation(context);
        }

        // Clear the action immediately so the same action can be re-triggered.
        context.read<AppSettingsBloc>().add(const ActionHandled());
      },
      builder: (context, state) {
        return Scaffold(
          backgroundColor: KeepLinksColors.current.background,
          appBar: AppBar(
            backgroundColor: KeepLinksColors.current.background,
            elevation: 0,
            scrolledUnderElevation: 0,
            centerTitle: true,
            title: Text(
              'Keep Links',
              style: TextStyle(
                color: KeepLinksColors.current.accent,
                fontWeight: FontWeight.bold,
                fontSize: 24,
              ),
            ),
          ),
          body: SafeArea(
            top: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 8),
                  Text(
                    'Settings',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      color: KeepLinksColors.current.title,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const SkinCard(),
                  const SizedBox(height: 16),
                  if (defaultTargetPlatform == TargetPlatform.android) ...[
                    _buildBackupCard(context, state),
                    const SizedBox(height: 16),
                  ],
                  // The Play Store is only on Android.
                  if (defaultTargetPlatform == TargetPlatform.android) ...[
                    _buildRateAppCard(context),
                    const SizedBox(height: 16),
                  ],
                  _buildGitHubCard(context),
                  const SizedBox(height: 16),
                  _buildPrivacyPolicyCard(context),
                  const SizedBox(height: 16),
                  _buildVersionCard(state.appVersion),
                  const SizedBox(height: 16),
                  _buildEraseDataCard(context, state.isErasing),
                  const SizedBox(height: paddingForBottomNavBar),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPrivacyPolicyCard(BuildContext context) {
    return _buildActionCard(
      icon: Symbols.privacy_tip,
      title: 'Privacy Policy',
      trailingIcon: Symbols.open_in_new,
      onTap: () {
        context.read<PrivacyPolicyBloc>().add(const OnVisitClicked());
      },
    );
  }

  Widget _buildBackupCard(BuildContext context, AppSettingsState state) {
    final bloc = context.read<AppSettingsBloc>();
    return BackupCard(
      backupStatus: state.backupStatus,
      isBusy: state.isBusy,
      onExport: () => bloc.add(const ShowExportDialogRequested()),
      onImport: () => bloc.add(const ImportRequested()),
      onInfo: () {
        Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const BackupHelpPage()));
      },
    );
  }

  Widget _buildRateAppCard(BuildContext context) {
    return _buildActionCard(
      icon: Symbols.star_rate,
      title: 'Rate App',
      subtitle: 'Tell others what you think on the Play Store.',
      trailingIcon: Symbols.open_in_new,
      onTap: () {
        context.read<AppSettingsBloc>().add(
          const OpenLinkRequested(kPlayStoreUrl),
        );
      },
    );
  }

  Widget _buildGitHubCard(BuildContext context) {
    return _buildActionCard(
      icon: Symbols.code,
      title: 'Give us a star on GitHub',
      subtitle: 'Keep Links is an open-source app on GitHub.',
      trailingIcon: Symbols.open_in_new,
      onTap: () {
        context.read<AppSettingsBloc>().add(
          const OpenLinkRequested(kGitHubUrl),
        );
      },
    );
  }

  Widget _buildVersionCard(String? appVersion) {
    return _buildActionCard(
      icon: Symbols.info,
      title: 'Keep Links version',
      trailingText: appVersion,
    );
  }

  Widget _buildActionCard({
    required IconData icon,
    required String title,
    VoidCallback? onTap,
    String? subtitle,
    IconData? trailingIcon,
    String? trailingText,
  }) {
    Widget? trailing;
    if (trailingIcon != null) {
      trailing = Icon(
        trailingIcon,
        size: 20,
        color: KeepLinksColors.current.subtitle,
      );
    } else if (trailingText != null) {
      trailing = Text(
        trailingText,
        style: TextStyle(fontSize: 14, color: KeepLinksColors.current.subtitle),
      );
    }

    return SettingsCard(
      child: ListTile(
        shape: const RoundedRectangleBorder(
          borderRadius: SettingsCard.borderRadius,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Icon(icon, color: KeepLinksColors.current.accent),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: KeepLinksColors.current.title,
          ),
        ),
        subtitle: subtitle == null
            ? null
            : Text(
                subtitle,
                style: TextStyle(
                  fontSize: 14,
                  color: KeepLinksColors.current.subtitle,
                ),
              ),
        trailing: trailing,
        onTap: onTap,
      ),
    );
  }

  Widget _buildEraseDataCard(BuildContext context, bool isErasing) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          context.read<AppSettingsBloc>().add(const ShowEraseDialogRequested());
        },
        borderRadius: BorderRadius.circular(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: KeepLinksColors.current.dangerSurface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: KeepLinksColors.current.error.withValues(alpha: 0.2),
              width: 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: KeepLinksColors.current.dangerFill,
                  borderRadius: BorderRadius.circular(12),
                ),
                alignment: Alignment.center,
                child: isErasing
                    ? SizedBox.square(
                        dimension: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: KeepLinksColors.current.error,
                        ),
                      )
                    : Icon(
                        Symbols.delete_forever,
                        color: KeepLinksColors.current.error,
                        size: 18,
                      ),
              ),
              const SizedBox(width: 12),
              Text(
                'Erase All Data',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: KeepLinksColors.current.error,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showExportConfirmation(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => ExportConfirmationWidget(
        onExport: () {
          context.read<AppSettingsBloc>().add(const ExportRequested());
        },
      ),
    );
  }

  void _showEraseDataConfirmation(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => EraseAllConfirmationWidget(
        onErase: () {
          context.read<AppSettingsBloc>().add(const EraseAllRequested());
        },
      ),
    );
  }
}
