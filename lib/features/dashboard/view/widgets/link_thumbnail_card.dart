import 'package:flutter/material.dart';
import 'package:keep_links/core/data/database/entity/url.dart';
import 'package:keep_links/core/utils/constants.dart';
import 'package:keep_links/features/dashboard/view/widgets/link_card_frame.dart';
import 'package:keep_links/features/dashboard/view/widgets/link_card_texts.dart';
import 'package:keep_links/features/dashboard/view/widgets/link_preview_image.dart';

/// A link in the thumbnail view's grid: the preview image across the top at
/// [kPreviewImageAspectRatio], then the title and URL. Every card has the
/// height [heightOf] returns, so a one-line title leaves room below it.
class LinkThumbnailCard extends StatelessWidget {
  const LinkThumbnailCard({
    super.key,
    required this.url,
    required this.imagePath,
    required this.onTap,
  });

  static const double _padding = 16;

  final Url url;

  /// Full path of the link's preview image, or `null` to show a placeholder.
  final String? imagePath;

  final VoidCallback onTap;

  /// Height of a card that is [width] wide.
  static double heightOf(BuildContext context, double width) {
    return width / kPreviewImageAspectRatio +
        _padding * 2 +
        LinkCardFrame.textHeightOf(context);
  }

  @override
  Widget build(BuildContext context) {
    return LinkCardFrame(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: kPreviewImageAspectRatio,
            child: LinkPreviewImage(imagePath: imagePath),
          ),
          // Expanded, so the texts get the space left under the image. If
          // heightOf is a pixel short on some font, the title gives up that
          // pixel instead of the card overflowing.
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(_padding),
              child: LinkCardTexts(title: url.title, url: url.url),
            ),
          ),
        ],
      ),
    );
  }
}
