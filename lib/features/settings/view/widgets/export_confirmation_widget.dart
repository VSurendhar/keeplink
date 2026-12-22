import 'package:keep_links/features/theme/colors.dart';
import 'package:material_ui/material_ui.dart';

class ExportConfirmationWidget extends StatelessWidget {
  const ExportConfirmationWidget({super.key, required this.onExport});

  final VoidCallback onExport;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      content: Text(
        'Export all data to Downloads?',
        style: TextStyle(
          fontSize: 16,
          color: KeepLinksColors.headerTitleColor,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () {
            Navigator.pop(context);
            onExport();
          },
          child: const Text('Export'),
        ),
      ],
    );
  }
}
