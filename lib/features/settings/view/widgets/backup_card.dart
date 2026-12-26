import 'package:keep_links/features/settings/bloc/app_settings_state.dart';
import 'package:keep_links/features/settings/view/widgets/settings_card.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// Export and import, grouped with the progress of whichever one is running.
class BackupCard extends StatelessWidget {
  const BackupCard({
    super.key,
    required this.backupStatus,
    required this.isBusy,
    required this.onExport,
    required this.onImport,
    required this.onInfo,
  });

  final AppSettingsBackupStatus backupStatus;

  /// Disables both buttons.
  final bool isBusy;

  final VoidCallback onExport;
  final VoidCallback onImport;

  /// Opens the explanation of export and import. Works even while busy.
  final VoidCallback onInfo;

  @override
  Widget build(BuildContext context) {
    final progressLabel = switch (backupStatus) {
      AppSettingsBackupStatus.exporting => 'Exporting your data…',
      AppSettingsBackupStatus.importing => 'Importing your data…',
      AppSettingsBackupStatus.idle ||
      AppSettingsBackupStatus.pickingFile => null,
    };

    return SettingsCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildHeader(),
            const SizedBox(height: 16),
            _buildButtons(),
            // The card grows to make room for the progress bar.
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
              alignment: Alignment.topCenter,
              child: progressLabel == null
                  ? const SizedBox(width: double.infinity)
                  : _buildProgress(progressLabel),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Icon(
          Symbols.settings_backup_restore,
          color: KeepLinksColors.current.accent,
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Backup',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color: KeepLinksColors.current.title,
                ),
              ),
              Text(
                'Save your data to a file or bring it back.',
                style: TextStyle(
                  fontSize: 14,
                  color: KeepLinksColors.current.subtitle,
                ),
              ),
            ],
          ),
        ),
        IconButton(
          tooltip: 'How backup works',
          onPressed: onInfo,
          icon: Icon(Symbols.info, color: KeepLinksColors.current.accent),
        ),
      ],
    );
  }

  Widget _buildButtons() {
    final accentColor = KeepLinksColors.current.accent;

    return Row(
      children: [
        Expanded(
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: accentColor,
              foregroundColor: KeepLinksColors.current.onAccent,
            ),
            onPressed: isBusy ? null : onExport,
            icon: const Icon(Symbols.upload, size: 18),
            label: const Text('Export'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: accentColor,
              side: isBusy
                  ? null
                  : BorderSide(color: accentColor.withValues(alpha: 0.4)),
            ),
            onPressed: isBusy ? null : onImport,
            icon: const Icon(Symbols.download, size: 18),
            label: const Text('Import'),
          ),
        ),
      ],
    );
  }

  Widget _buildProgress(String label) {
    final accentColor = KeepLinksColors.current.accent;

    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LinearProgressIndicator(
            minHeight: 4,
            borderRadius: const BorderRadius.all(Radius.circular(2)),
            color: accentColor,
            backgroundColor: accentColor.withValues(alpha: 0.2),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              color: KeepLinksColors.current.subtitle,
            ),
          ),
        ],
      ),
    );
  }
}
