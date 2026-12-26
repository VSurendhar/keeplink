import 'package:keep_links/features/settings/view/widgets/settings_card.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// Explains export and import in everyday words: what happens, when it works
/// and when it doesn't.
class BackupHelpPage extends StatelessWidget {
  const BackupHelpPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.background,
      appBar: AppBar(
        backgroundColor: context.colors.background,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        title: Text(
          'About Backup',
          style: TextStyle(
            color: context.colors.accent,
            fontWeight: FontWeight.bold,
            fontSize: 24,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildSection(
              context,
              icon: Symbols.upload,
              title: 'Export: save a copy',
              howItWorks: const [
                'Tap Export, then confirm.',
                'One backup file is saved on your phone, in the Downloads folder, '
                    'inside keep_links and then exports.',
                'It holds your links, folders, tags and pictures, including the '
                    'ones in Trash. Your app settings are not saved.',
                'Each export makes a new file. Older files stay where they are.',
              ],
              worksWhen: const [
                'Your phone has enough free space.',
                'On older phones, you allow the app to use storage when asked.',
                'You see "Export done" at the end.',
                'If a picture is missing from your phone, the link is still '
                    'saved, just without the picture.',
              ],
              failsWhen: const [
                'You don\'t allow storage access on an older phone. Turn it on '
                    'in your phone\'s Settings, then try again.',
                'Something else goes wrong, such as your phone running out of '
                    'space. Free some space, then try again.',
              ],
            ),
            const SizedBox(height: 16),
            _buildSection(
              context,
              icon: Symbols.download,
              title: 'Import: bring it back',
              howItWorks: const [
                'Tap Import, then choose a backup file. Its name starts with '
                    'keep_links_backup.',
                'Everything in the file is added to what you already have. '
                    'Nothing you have now is deleted.',
                'A folder or tag with the same name as yours is combined with '
                    'it, not made twice.',
                'Links that were in Trash go back to Trash.',
              ],
              worksWhen: const [
                'The file was made by Keep Links and has not been changed.',
                'None of your links has the same web address or name as a link '
                    'in the file. Links in Trash don\'t count.',
                'You see "Import done" at the end.',
              ],
              failsWhen: const [
                'A link in the file is already saved in your app. You see '
                    '"Duplicate link found".',
                'A link in the file has the same name as one of yours. You see '
                    '"Duplicate title found".',
                'The file is damaged, incomplete or not a Keep Links backup. '
                    'You see "Error, the file is corrupted."',
                'Something else goes wrong, such as your phone running out of '
                    'space.',
              ],
              failureNote:
                  'If an import fails, nothing from the file is added. Your '
                  'links stay as they were.',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context, {
    required IconData icon,
    required String title,
    required List<String> howItWorks,
    required List<String> worksWhen,
    required List<String> failsWhen,
    String? failureNote,
  }) {
    return SettingsCard(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: context.colors.accent),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: context.colors.title,
                    ),
                  ),
                ),
              ],
            ),
            ..._buildPoints(
              context,
              heading: 'How it works',
              icon: Symbols.arrow_right,
              iconColor: context.colors.accent,
              points: howItWorks,
            ),
            ..._buildPoints(
              context,
              heading: 'When it works',
              icon: Symbols.check_circle,
              iconColor: context.colors.success,
              points: worksWhen,
            ),
            ..._buildPoints(
              context,
              heading: 'When it can fail',
              icon: Symbols.error,
              iconColor: context.colors.error,
              points: failsWhen,
            ),
            if (failureNote != null) ...[
              const SizedBox(height: 8),
              Text(
                failureNote,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: context.colors.title,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _buildPoints(
    BuildContext context, {
    required String heading,
    required IconData icon,
    required Color iconColor,
    required List<String> points,
  }) {
    return [
      const SizedBox(height: 16),
      Text(
        heading,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: context.colors.title,
        ),
      ),
      for (final point in points)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 18, color: iconColor),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  point,
                  style: TextStyle(
                    fontSize: 14,
                    color: context.colors.subtitle,
                  ),
                ),
              ),
            ],
          ),
        ),
    ];
  }
}
