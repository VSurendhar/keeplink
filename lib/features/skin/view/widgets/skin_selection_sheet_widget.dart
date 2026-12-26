import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:keep_links/common/widgets/sheet_drag_handle.dart';
import 'package:keep_links/core/data/hive/models/app_settings.dart';
import 'package:keep_links/features/skin/cubit/skin_cubit.dart';
import 'package:keep_links/features/skin/view/widgets/skin_option_tile.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';
import 'package:material_ui/material_ui.dart';

class SkinSelectionSheetWidget extends StatelessWidget {
  const SkinSelectionSheetWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final selected = context.select((SkinCubit cubit) => cubit.state.skin);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SheetDragHandle(),
            const SizedBox(height: 16),
            Text(
              'Select Skin',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w600,
                color: KeepLinksColors.current.title,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "The whole app is recoloured from the skin's seed colour.",
              style: TextStyle(
                fontSize: 14,
                color: KeepLinksColors.current.subtitle,
              ),
            ),
            const SizedBox(height: 8),
            for (final skin in AppSkin.values)
              SkinOptionTile(
                skin: skin,
                isSelected: skin == selected,
                onTap: () {
                  context.read<SkinCubit>().selectSkin(skin);
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ),
    );
  }
}
