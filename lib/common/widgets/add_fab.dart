import 'package:material_ui/material_ui.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';

class AddFab extends StatelessWidget {
  const AddFab({super.key, required this.onPressed, this.tooltip});

  static const double size = 56;

  final VoidCallback onPressed;

  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: FloatingActionButton(
        // No hero: the home tabs share one route (IndexedStack), so their
        // FABs would share the default hero tag and crash.
        heroTag: null,
        tooltip: tooltip,
        backgroundColor: KeepLinksColors.current.accent,
        foregroundColor: KeepLinksColors.current.onAccent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        onPressed: onPressed,
        child: const Icon(Icons.add_rounded, size: 32),
      ),
    );
  }
}
