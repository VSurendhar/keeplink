import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keep_links/features/settings/view/widgets/settings_card.dart';
import 'package:keep_links/features/skin/cubit/skin_cubit.dart';
import 'package:keep_links/features/skin/view/show_skin_selection_sheet.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:material_ui/material_ui.dart';

/// The settings row that names the current skin and opens the picker.
class SkinCard extends StatelessWidget {
  const SkinCard({super.key});

  @override
  Widget build(BuildContext context) {
    final skin = context.select((SkinCubit cubit) => cubit.state.skin);
    final colors = KeepLinksColors.of(skin);

    return SettingsCard(
      child: ListTile(
        shape: const RoundedRectangleBorder(
          borderRadius: SettingsCard.borderRadius,
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: colors.selectedFill,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Symbols.format_paint, size: 20, color: colors.accent),
        ),
        title: Text(
          'Skin',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: colors.title,
          ),
        ),
        subtitle: Text(
          skin.label,
          style: TextStyle(fontSize: 14, color: colors.subtitle),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildDots(colors),
            const SizedBox(width: 8),
            Icon(Symbols.chevron_right, size: 20, color: colors.subtitle),
          ],
        ),
        onTap: () => showSkinSelectionSheet(context),
      ),
    );
  }

  /// Three overlapping samples of the skin.
  Widget _buildDots(KeepLinksColors colors) {
    const size = 16.0;
    const step = 12.0;
    final samples = [colors.primary, colors.accent, colors.placeholderFill];

    return SizedBox(
      width: size + step * (samples.length - 1),
      height: size,
      child: Stack(
        children: [
          for (final (index, color) in samples.indexed)
            Positioned(
              left: step * index,
              child: Container(
                width: size,
                height: size,
                decoration: BoxDecoration(
                  color: color,
                  shape: BoxShape.circle,
                  border: Border.all(color: colors.surface),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
