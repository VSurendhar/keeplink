import 'package:keep_links/core/data/hive/models/app_settings.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// One skin in the picker: a preview swatch, its name and what it looks like.
class SkinOptionTile extends StatelessWidget {
  const SkinOptionTile({
    super.key,
    required this.skin,
    required this.isSelected,
    required this.onTap,
  });

  final AppSkin skin;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final current = KeepLinksColors.current;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: _buildSwatch(KeepLinksColors.of(skin)),
      title: Text(
        skin.label,
        style: TextStyle(
          fontSize: 16,
          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
          color: isSelected ? current.accent : current.title,
        ),
      ),
      subtitle: Text(
        skin.description,
        style: TextStyle(fontSize: 14, color: current.subtitle),
      ),
      trailing: isSelected
          ? Icon(Symbols.check, size: 24, color: current.accent)
          : null,
      selected: isSelected,
      onTap: onTap,
    );
  }

  Widget _buildSwatch(KeepLinksColors colors) {
    return Container(
      width: 44,
      height: 44,
      clipBehavior: Clip.antiAlias,
      foregroundDecoration: BoxDecoration(
        border: Border.all(color: colors.border),
        borderRadius: BorderRadius.circular(16),
      ),
      decoration: BoxDecoration(
        color: colors.placeholderFill,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Stack(
        children: [
          Container(height: 22, color: colors.primary),
          Positioned(
            right: 6,
            bottom: 6,
            child: Container(
              width: 16,
              height: 16,
              decoration: BoxDecoration(
                color: colors.accent,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
