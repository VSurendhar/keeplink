import 'package:keep_links/features/skin/view/widgets/skin_selection_sheet_widget.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Lets the user pick a skin. `SkinCubit` sits above the navigator, so the
/// sheet reads it from its own context.
Future<void> showSkinSelectionSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: KeepLinksColors.current.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => const SkinSelectionSheetWidget(),
  );
}
