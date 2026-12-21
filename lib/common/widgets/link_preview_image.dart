import 'dart:io';

import 'package:material_ui/material_ui.dart';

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
    return const ColoredBox(
      color: Color(0xFFF5EDE8),
      child: Center(
        child: Icon(Icons.photo, size: 32, color: Color(0xFFE0D5CE)),
      ),
    );
  }
}
