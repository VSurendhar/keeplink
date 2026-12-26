import 'package:material_ui/material_ui.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';

/// A stack of up to three layers previewing a folder's links.
///
/// The first (front) layer is always shown and holds the folder's first URL.
/// The second layer is shown from two links, and the third from three.
class FolderPreview extends StatelessWidget {
  const FolderPreview({
    super.key,
    required this.totalUrl,
    required this.firstUrl,
  });

  static const double _layerHeight = 56;

  /// How far each layer sticks out above, and is inset from, the one in front.
  static const double _layerOffset = 8;

  static const double totalHeight = _layerHeight + _layerOffset * 2;

  /// Number of URLs in the folder.
  final int totalUrl;

  /// Address shown on the first layer, or `null` if the folder has no URLs.
  final String? firstUrl;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: totalHeight,
      child: Stack(
        children: [
          if (totalUrl > 2)
            _buildLayer(
              offset: _layerOffset * 2,
              color: KeepLinksColors.current.folderBackLayer,
              borderColor: KeepLinksColors.current.folderLayerBorder,
            ),
          if (totalUrl > 1)
            _buildLayer(
              offset: _layerOffset,
              color: KeepLinksColors.current.folderMiddleLayer,
              borderColor: KeepLinksColors.current.folderLayerBorder,
            ),
          _buildLayer(
            offset: 0,
            color: KeepLinksColors.current.surface,
            borderColor: KeepLinksColors.current.folderFrontBorder,
            child: _buildUrlText(),
          ),
        ],
      ),
    );
  }

  Widget _buildLayer({
    required double offset,
    required Color color,
    required Color borderColor,
    Widget? child,
  }) {
    return Positioned(
      left: offset,
      right: offset,
      bottom: offset,
      height: _layerHeight,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.centerLeft,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor),
        ),
        child: child,
      ),
    );
  }

  Widget _buildUrlText() {
    final url = firstUrl;
    return Text(
      url ?? 'No links yet',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 12,
        fontWeight: url == null ? FontWeight.w400 : FontWeight.w500,
        color: url == null
            ? KeepLinksColors.current.textMuted
            : KeepLinksColors.current.accent,
      ),
    );
  }
}
