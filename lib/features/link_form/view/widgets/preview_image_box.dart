import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:keep_links/common/widgets/dashed_border_painter.dart';
import 'package:keep_links/core/utils/constants.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';

/// The link's preview image box, shaped to [kPreviewImageAspectRatio].
///
/// States:
/// - **Empty** ([imagePath] is `null`): dashed border, camera icon and
///   "Add preview image".
/// - **Saving** ([isSaving]): same box with a centred spinner; taps are
///   ignored.
/// - **Image**: the file at [imagePath], cropped to fill the box. Falls back
///   to the empty state if the file can't be read.
///
/// Tapping the box (except while saving) calls [onTap].
class PreviewImageBox extends StatelessWidget {
  const PreviewImageBox({
    super.key,
    required this.imagePath,
    required this.isSaving,
    required this.onTap,
  });

  final String? imagePath;
  final bool isSaving;
  final VoidCallback onTap;

  static const double _radius = 16;
  static const double _borderWidth = 1.5;
  static const double _iconSize = 32;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: kPreviewImageAspectRatio,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_radius),
        child: Stack(
          children: [
            Positioned.fill(child: _buildContent(context)),
            Positioned.fill(
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(onTap: isSaving ? null : onTap),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    if (isSaving) {
      return _buildDashedFrame(
        context,
        child: CircularProgressIndicator(color: context.colors.accentStrong),
      );
    }
    final path = imagePath;
    if (path == null) return _buildEmpty(context);
    return Image.file(
      File(path),
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) => _buildEmpty(context),
    );
  }

  Widget _buildEmpty(BuildContext context) {
    return _buildDashedFrame(
      context,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.photo_camera_outlined,
            color: context.colors.accentStrong,
            size: _iconSize,
          ),
          const SizedBox(height: 8),
          Text(
            'Add preview image',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: context.colors.textMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDashedFrame(BuildContext context, {required Widget child}) {
    return CustomPaint(
      foregroundPainter: DashedBorderPainter(
        color: context.colors.border,
        strokeWidth: _borderWidth,
        radius: _radius,
      ),
      child: ColoredBox(
        color: context.colors.placeholderFill,
        child: Center(child: child),
      ),
    );
  }
}
