import 'package:flutter/material.dart';
import 'package:keep_links/features/dashboard/bloc/dashboard_state.dart';
import 'package:keep_links/features/theme/colors.dart';
import 'package:keep_links/features/theme/theme.dart';
import 'package:material_symbols_icons/symbols.dart';

/// Two icons to switch between the thumbnail and list views. The selected
/// one is highlighted.
class ViewModeToggle extends StatelessWidget {
  const ViewModeToggle({
    super.key,
    required this.viewMode,
    required this.onChanged,
  });

  final DashboardViewMode viewMode;
  final ValueChanged<DashboardViewMode> onChanged;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: KeepLinksTheme.secondary,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildOption(
              mode: DashboardViewMode.thumbnail,
              icon: Symbols.tile_small,
              tooltip: 'Thumbnail view',
            ),
            const SizedBox(width: 4),
            _buildOption(
              mode: DashboardViewMode.list,
              icon: Icons.view_list,
              tooltip: 'List view',
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOption({
    required DashboardViewMode mode,
    required IconData icon,
    required String tooltip,
  }) {
    final isSelected = mode == viewMode;
    final radius = BorderRadius.circular(4);

    return Tooltip(
      message: tooltip,
      child: Material(
        color: isSelected ? Colors.white : Colors.transparent,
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
                  ? KeepLinksColors.appBarTitleColor
                  : const Color(0xFF857B74),
            ),
          ),
        ),
      ),
    );
  }
}
