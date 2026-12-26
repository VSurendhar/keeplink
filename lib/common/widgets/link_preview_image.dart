import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';

/// A link's preview image, cropped to fill the space it is given. Shows a
/// placeholder when there is no image or it can't be read.
class LinkPreviewImage extends StatelessWidget {
  const LinkPreviewImage({super.key, required this.imagePath});

  /// Full path of the preview image, or `null` to show the placeholder.
  final String? imagePath;

  @override
  Widget build(BuildContext context) {
    final path = imagePath;
    if (path == null) return _buildPlaceholder();

    return Image.file(
      File(path),
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => _buildPlaceholder(),
    );
  }

  Widget _buildPlaceholder() {
    return ColoredBox(
      color: KeepLinksColors.current.placeholderFill,
      child: Center(
        child: Icon(
          Icons.photo,
          size: 32,
          color: KeepLinksColors.current.border,
        ),
      ),
    );
  }
}
