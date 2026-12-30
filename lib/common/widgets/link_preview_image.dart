import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';

class LinkPreviewImage extends StatelessWidget {
  const LinkPreviewImage({super.key, required this.imagePath});

  final String? imagePath;

  @override
  Widget build(BuildContext context) {
    final path = imagePath;
    if (path == null) return _buildPlaceholder(context);

    return Image.file(
      File(path),
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => _buildPlaceholder(context),
    );
  }

  Widget _buildPlaceholder(BuildContext context) {
    return ColoredBox(
      color: context.colors.placeholderFill,
      child: Center(
        child: Icon(Icons.photo, size: 32, color: context.colors.border),
      ),
    );
  }
}
