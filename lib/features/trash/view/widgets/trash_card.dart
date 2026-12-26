import 'package:material_ui/material_ui.dart';
import 'package:keep_links/common/widgets/delete_icon_button.dart';
import 'package:keep_links/common/widgets/link_preview_image.dart';
import 'package:keep_links/core/utils/constants.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';
import 'package:keep_links/features/trash/bloc/trash_bloc.dart';

/// A trashed link: its preview image, name, URL, and its folder and tags in
/// one scrollable line, with restore and delete buttons.
///
/// It can't be opened: a trashed link can only be restored or deleted. Every
/// card has the height [heightOf] returns.
class TrashCard extends StatelessWidget {
  const TrashCard({
    super.key,
    required this.trashedUrl,
    required this.imagePath,
    required this.onRestore,
    required this.onDelete,
  });

  static const double _imageHeight = 64;
  static const double _titleFontSize = 16;
  static const double _smallFontSize = 12;
  static const double _lineHeight = 1.5;

  final TrashedUrl trashedUrl;

  /// Full path of the link's preview image, or `null` to show a placeholder.
  final String? imagePath;

  final VoidCallback onRestore;
  final VoidCallback onDelete;

  static double heightOf(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);
    final textHeight =
        (textScaler.scale(_titleFontSize) +
            textScaler.scale(_smallFontSize) * 2) *
        _lineHeight;
    // Gaps between the texts, and the chips' paddings and borders.
    const textSpacing = 16.0;
    // Paddings and borders around the content.
    const cardSpacing = 34.0;
    final contentHeight = textHeight + textSpacing;
    return cardSpacing +
        (contentHeight > _imageHeight ? contentHeight : _imageHeight);
  }

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(24);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: context.colors.shadow.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: context.colors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: BorderSide(color: context.colors.cardBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Row(
            children: [
              _buildImage(),
              const SizedBox(width: 16),
              Expanded(child: _buildDetails(context)),
              const SizedBox(width: 8),
              _buildButtons(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: _imageHeight,
        child: AspectRatio(
          aspectRatio: kPreviewImageAspectRatio,
          child: LinkPreviewImage(imagePath: imagePath),
        ),
      ),
    );
  }

  Widget _buildDetails(BuildContext context) {
    final url = trashedUrl.url;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          url.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: _titleFontSize,
            height: _lineHeight,
            fontWeight: FontWeight.w500,
            color: context.colors.title,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          url.url,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: _smallFontSize,
            height: _lineHeight,
            fontWeight: FontWeight.w400,
            color: context.colors.textMuted,
          ),
        ),
        const SizedBox(height: 8),
        _buildFolderAndTags(context),
      ],
    );
  }

  /// The folder and tags the link returns to when restored, in one line that
  /// scrolls sideways.
  Widget _buildFolderAndTags(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildChip(
            context,
            icon: Icons.folder_outlined,
            label: trashedUrl.folder.folderName,
          ),
          for (final tag in trashedUrl.tags) ...[
            const SizedBox(width: 4),
            _buildChip(context, label: tag.tagName),
          ],
        ],
      ),
    );
  }

  Widget _buildChip(
    BuildContext context, {
    required String label,
    IconData? icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: context.colors.cardBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: context.colors.accent),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: _smallFontSize,
              height: _lineHeight,
              fontWeight: FontWeight.w500,
              color: context.colors.accent,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButtons(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Tooltip(
          message: 'Restore',
          child: InkWell(
            onTap: onRestore,
            customBorder: const CircleBorder(),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Icon(
                Icons.restore_rounded,
                size: 20,
                color: context.colors.accent,
              ),
            ),
          ),
        ),
        Tooltip(
          message: 'Delete permanently',
          child: DeleteIconButton(onTap: onDelete),
        ),
      ],
    );
  }
}
