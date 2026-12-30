import 'package:material_ui/material_ui.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';

class FolderPreview extends StatelessWidget {
  const FolderPreview({
    super.key,
    required this.totalUrl,
    required this.firstUrl,
  });

  static const double _layerHeight = 56;

  static const double _layerOffset = 8;

  static const double totalHeight = _layerHeight + _layerOffset * 2;

  final int totalUrl;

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
              color: context.colors.folderBackLayer,
              borderColor: context.colors.folderLayerBorder,
            ),
          if (totalUrl > 1)
            _buildLayer(
              offset: _layerOffset,
              color: context.colors.folderMiddleLayer,
              borderColor: context.colors.folderLayerBorder,
            ),
          _buildLayer(
            offset: 0,
            color: context.colors.surface,
            borderColor: context.colors.folderFrontBorder,
            child: _buildUrlText(context),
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

  Widget _buildUrlText(BuildContext context) {
    final url = firstUrl;
    return Text(
      url ?? 'No links yet',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 12,
        fontWeight: url == null ? FontWeight.w400 : FontWeight.w500,
        color: url == null ? context.colors.textMuted : context.colors.accent,
      ),
    );
  }
}
