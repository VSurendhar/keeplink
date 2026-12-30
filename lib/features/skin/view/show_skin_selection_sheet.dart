import 'package:keep_links/features/skin/view/widgets/skin_selection_sheet_widget.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showSkinSelectionSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: context.colors.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const SkinSelectionSheetWidget(),
  );
}
