import 'package:material_ui/material_ui.dart';
import 'package:keep_links/core/data/database/entity/tag.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';

class TagSelectionWidget extends StatelessWidget {
  const TagSelectionWidget({
    super.key,
    required this.tags,
    this.onRemoveTag,
    this.onAddTagTap,
  });

  final List<Tag> tags;
  final ValueChanged<Tag>? onRemoveTag;
  final VoidCallback? onAddTagTap;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 8,
      children: [
        ...tags.map((tag) => _buildTagChip(tag)),
        _buildAddTagButton(),
      ],
    );
  }

  Widget _buildTagChip(Tag tag) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: KeepLinksColors.current.primary.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            tag.tagName,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: KeepLinksColors.current.title,
            ),
          ),
          const SizedBox(width: 6),
          GestureDetector(
            onTap: () => onRemoveTag?.call(tag),
            behavior: HitTestBehavior.opaque,
            child: Icon(
              Icons.close_rounded,
              size: 14,
              color: KeepLinksColors.current.subtitle,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddTagButton() {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onAddTagTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: KeepLinksColors.current.dashedBorder,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '+ Add Tag',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: KeepLinksColors.current.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
