import 'package:material_ui/material_ui.dart';
import 'package:keep_links/common/models/link_sort_option.dart';
import 'package:keep_links/features/theme/colors.dart';

/// A compact sort icon button that opens a popup menu of [LinkSortOption]s.
class LinkSortButton extends StatelessWidget {
  const LinkSortButton({
    super.key,
    required this.sortOption,
    required this.onChanged,
  });

  final LinkSortOption sortOption;
  final ValueChanged<LinkSortOption> onChanged;

  @override
  Widget build(BuildContext context) {
    final isCustomSort = sortOption != LinkSortOption.lastUpdatedNewest;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
      ),
      child: PopupMenuButton<LinkSortOption>(
        tooltip: 'Sort links',
        onSelected: onChanged,
        color: Colors.white,
        elevation: 0,
        shadowColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFFF5E1D3)),
        ),
        offset: const Offset(0, 40),
        padding: const EdgeInsets.all(8),
        iconSize: 20,
        style: const ButtonStyle(
          splashFactory: NoSplash.splashFactory,
          overlayColor: WidgetStatePropertyAll(Colors.transparent),
          minimumSize: WidgetStatePropertyAll(Size.zero),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          visualDensity: VisualDensity.standard,
        ),
        itemBuilder: (context) => [
          for (final option in LinkSortOption.values)
            _buildMenuItem(option, isSelected: option == sortOption),
        ],
        icon: Icon(
          Icons.sort_rounded,
          color: isCustomSort
              ? KeepLinksColors.appBarTitleColor
              : const Color(0xFF857B74),
        ),
      ),
    );
  }

  PopupMenuItem<LinkSortOption> _buildMenuItem(
    LinkSortOption option, {
    required bool isSelected,
  }) {
    return PopupMenuItem<LinkSortOption>(
      value: option,
      child: Row(
        children: [
          Expanded(
            child: Text(
              option.label,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected
                    ? KeepLinksColors.appBarTitleColor
                    : KeepLinksColors.headerTitleColor,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Icon(
            Icons.check_rounded,
            size: 18,
            color: isSelected
                ? KeepLinksColors.appBarTitleColor
                : Colors.transparent,
          ),
        ],
      ),
    );
  }
}
