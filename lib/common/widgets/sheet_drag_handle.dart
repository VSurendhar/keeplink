import 'package:material_ui/material_ui.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';

/// The small bar at the top of a bottom sheet.
class SheetDragHandle extends StatelessWidget {
  const SheetDragHandle({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: 32,
        height: 4,
        decoration: BoxDecoration(
          color: KeepLinksColors.current.border,
          borderRadius: BorderRadius.circular(2),
        ),
      ),
    );
  }
}
