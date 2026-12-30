import 'package:material_ui/material_ui.dart';
import 'package:keep_links/core/data/database/entity/tag.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';

class TagFilterChips extends StatelessWidget {
  const TagFilterChips({
    super.key,
    required this.tags,
    required this.selectedTagId,
    required this.onSelected,
  });

  final List<Tag> tags;

  final int? selectedTagId;

  final ValueChanged<int?> onSelected;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildChip(
            context,
            label: 'All Items',
            isSelected: selectedTagId == null,
            onTap: () => onSelected(null),
          ),
          for (final tag in tags) ...[
            const SizedBox(width: 8),
            _buildChip(
              context,
              label: tag.tagName,
              isSelected: tag.id == selectedTagId,
              onTap: () => onSelected(tag.id),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildChip(
    BuildContext context, {
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(16),
      side: BorderSide(
        color: isSelected
            ? context.colors.primary.withValues(alpha: 0.4)
            : Colors.transparent,
      ),
    );

    return Material(
      color: isSelected
          ? context.colors.primary.withValues(alpha: 0.2)
          : context.colors.secondary,
      shape: shape,
      child: InkWell(
        onTap: onTap,
        customBorder: shape,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
              color: isSelected
                  ? context.colors.title
                  : context.colors.textMuted,
            ),
          ),
        ),
      ),
    );
  }
}
