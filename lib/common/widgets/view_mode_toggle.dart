import 'package:material_ui/material_ui.dart';
import 'package:keep_links/common/models/link_view_mode.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';
import 'package:material_symbols_icons/symbols.dart';

/// Two icons to switch between the thumbnail and list views. The selected
/// one is highlighted.
class ViewModeToggle extends StatelessWidget {
  const ViewModeToggle({
    super.key,
    required this.viewMode,
    required this.onChanged,
  });

  final LinkViewMode viewMode;
  final ValueChanged<LinkViewMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.secondary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildOption(
              context,
              mode: LinkViewMode.thumbnail,
              icon: Symbols.tile_small,
              tooltip: 'Thumbnail view',
            ),
            const SizedBox(width: 4),
            _buildOption(
              context,
              mode: LinkViewMode.list,
              icon: Icons.view_list,
              tooltip: 'List view',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOption(
    BuildContext context, {
    required LinkViewMode mode,
    required IconData icon,
    required String tooltip,
  }) {
    final isSelected = mode == viewMode;
    final radius = BorderRadius.circular(4);

    return Tooltip(
      message: tooltip,
      child: Material(
        color: isSelected ? context.colors.surface : Colors.transparent,
        borderRadius: radius,
        child: InkWell(
          onTap: () => onChanged(mode),
          borderRadius: radius,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Icon(
              icon,
              size: 20,
              color: isSelected
                  ? context.colors.accent
                  : context.colors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}
