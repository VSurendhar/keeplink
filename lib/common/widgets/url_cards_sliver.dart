import 'package:material_ui/material_ui.dart';
import 'package:keep_links/common/models/link_view_mode.dart';
import 'package:keep_links/common/widgets/url_list_card.dart';
import 'package:keep_links/common/widgets/url_thumbnail_card.dart';
import 'package:keep_links/core/data/database/entity/url.dart';

/// [urls] as a sliver: two thumbnail cards per row, or one list card per
/// row, depending on [viewMode].
class UrlCardsSliver extends StatelessWidget {
  const UrlCardsSliver({
    super.key,
    required this.urls,
    required this.viewMode,
    required this.imagePathOf,
    required this.onTap,
  });

  static const double _spacing = 8;

  final List<Url> urls;
  final LinkViewMode viewMode;

  /// Full path of a link's preview image, or `null` to show a placeholder.
  final String? Function(Url url) imagePathOf;

  /// Called with the tapped link.
  final ValueChanged<Url> onTap;

  @override
  Widget build(BuildContext context) {
    return switch (viewMode) {
      LinkViewMode.thumbnail => _buildGrid(),
      LinkViewMode.list => _buildList(context),
    };
  }

  /// Two cards per row. The card height follows the width, so every image
  /// keeps the preview image shape.
  Widget _buildGrid() {
    return SliverLayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.crossAxisExtent - _spacing) / 2;

        return SliverGrid.builder(
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: _spacing,
            crossAxisSpacing: _spacing,
            mainAxisExtent: LinkThumbnailCard.heightOf(context, cardWidth),
          ),
          itemCount: urls.length,
          itemBuilder: (context, index) {
            final url = urls[index];
            return LinkThumbnailCard(
              url: url,
              imagePath: imagePathOf(url),
              onTap: () => onTap(url),
            );
          },
        );
      },
    );
  }

  Widget _buildList(BuildContext context) {
    final cardHeight = LinkListCard.heightOf(context);

    return SliverList.separated(
      itemCount: urls.length,
      separatorBuilder: (context, index) => const SizedBox(height: _spacing),
      itemBuilder: (context, index) {
        final url = urls[index];
        return SizedBox(
          height: cardHeight,
          child: LinkListCard(
            url: url,
            imagePath: imagePathOf(url),
            onTap: () => onTap(url),
          ),
        );
      },
    );
  }
}
