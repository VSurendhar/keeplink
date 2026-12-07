import 'dart:io';

import 'package:flutter/material.dart';
import 'package:keep_links/common/widgets/delete_icon_button.dart';
import 'package:keep_links/features/theme/colors.dart';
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

  static const double _imageSize = 88;
  static const double _titleFontSize = 16;
  static const double _smallFontSize = 12;
  static const double _lineHeight = 1.5;
  static const Color _borderColor = Color(0xFFF5E1D3);
  static const Color _mutedColor = Color(0xFF857B74);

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
        (contentHeight > _imageSize ? contentHeight : _imageSize);
  }

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(24);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2D2926).withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius,
          side: const BorderSide(color: _borderColor),
        ),
        clipBehavior: Clip.antiAlias,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              _buildImage(),
              const SizedBox(width: 16),
              Expanded(child: _buildDetails()),
              const SizedBox(width: 8),
              _buildButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildImage() {
    final path = imagePath;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox.square(
        dimension: _imageSize,
        child: path == null
            ? _buildPlaceholder()
            : Image.file(
                File(path),
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    _buildPlaceholder(),
              ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return const ColoredBox(
      color: Color(0xFFF5EDE8),
      child: Center(
        child: Icon(Icons.link_rounded, size: 32, color: Color(0xFFE0D5CE)),
      ),
    );
  }

  Widget _buildDetails() {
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
            color: KeepLinksColors.headerTitleColor,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          url.url,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: _smallFontSize,
            height: _lineHeight,
            fontWeight: FontWeight.w400,
            color: _mutedColor,
          ),
        ),
        const SizedBox(height: 8),
        _buildFolderAndTags(),
      ],
    );
  }

  /// The folder and tags the link returns to when restored, in one line that
  /// scrolls sideways.
  Widget _buildFolderAndTags() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _buildChip(
            icon: Icons.folder_outlined,
            label: trashedUrl.folder.folderName,
          ),
          for (final tag in trashedUrl.tags) ...[
            const SizedBox(width: 4),
            _buildChip(label: '#${tag.tagName}'),
          ],
        ],
      ),
    );
  }

  Widget _buildChip({required String label, IconData? icon}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: KeepLinksColors.appBarTitleColor),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: _smallFontSize,
              height: _lineHeight,
              fontWeight: FontWeight.w500,
              color: KeepLinksColors.appBarTitleColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildButtons() {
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
                color: KeepLinksColors.appBarTitleColor,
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
