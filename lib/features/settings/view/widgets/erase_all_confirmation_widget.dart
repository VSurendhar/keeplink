import 'package:material_ui/material_ui.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';

class EraseAllConfirmationWidget extends StatelessWidget {
  const EraseAllConfirmationWidget({super.key, required this.onErase});

  final VoidCallback onErase;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: KeepLinksColors.current.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Erase All Data',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: KeepLinksColors.current.danger,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'This permanently deletes all your links, including those in the trash, and all your folders and tags. This action cannot be undone.',
              style: TextStyle(
                fontSize: 14,
                color: KeepLinksColors.current.accentStrong,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Spacer(),
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'Cancel',
                    style: TextStyle(color: KeepLinksColors.current.textMuted),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: KeepLinksColors.current.danger,
                    foregroundColor: KeepLinksColors.current.onAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () {
                    Navigator.pop(context);
                    onErase();
                  },
                  child: const Text('Erase'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
