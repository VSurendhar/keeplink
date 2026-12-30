import 'package:material_ui/material_ui.dart';
import 'package:keep_links/features/trash/dialog/trash_confirmation_dialog.dart';

Future<bool> showDeleteAllLinksDialog(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (_) => const TrashConfirmationDialog(
      title: 'Delete All Links',
      message: 'Delete all links in the trash permanently? This action cannot be undone.',
      confirmLabel: 'Delete All',
    ),
  );
  return confirmed ?? false;
}
