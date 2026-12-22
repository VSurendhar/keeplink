import 'package:material_ui/material_ui.dart';
import 'package:keep_links/common/widgets/sheet_drag_handle.dart';
import 'package:keep_links/features/theme/colors.dart';
import 'package:keep_links/features/theme/theme.dart';

/// Tells the user that the privacy policy has changed.
///
/// Returns `true` when "Visit" was tapped, or `null` if the sheet was
/// dismissed.
Future<bool?> showPrivacyPolicySheet(BuildContext context) {
  return showModalBottomSheet<bool>(
    context: context,
    backgroundColor: Colors.white,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (context) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetDragHandle(),
            const SizedBox(height: 16),
            Text(
              'Privacy policy has been changed. '
              'Please make sure to have a look at it.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w500,
                color: KeepLinksColors.headerTitleColor,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: KeepLinksTheme.primary,
                foregroundColor: const Color(0xFF7A4326),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text(
                'Visit',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
