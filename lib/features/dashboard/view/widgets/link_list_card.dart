import 'package:flutter/material.dart';
import 'package:keep_links/core/data/database/entity/url.dart';
import 'package:keep_links/core/utils/constants.dart';
import 'package:keep_links/features/dashboard/view/widgets/link_card_frame.dart';
import 'package:keep_links/features/dashboard/view/widgets/link_card_texts.dart';
import 'package:keep_links/features/dashboard/view/widgets/link_preview_image.dart';

/// A link in the list view: a square preview image, then the title and URL.
/// Every card has the height [heightOf] returns.
class LinkListCard extends StatelessWidget {
  const LinkListCard({
    super.key,
    required this.url,
    required this.imagePath,
    required this.onTap,
  });

  static const double _imageSize = 64;
  static const double _padding = 8;

  final Url url;

  /// Full path of the link's preview image, or `null` to show a placeholder.
  final String? imagePath;

  final VoidCallback onTap;

  static double heightOf(BuildContext context) {
    final textHeight = LinkCardFrame.textHeightOf(context);
    final contentHeight = textHeight > _imageSize ? textHeight : _imageSize;
    return contentHeight + _padding * 2;
  }

  @override
  Widget build(BuildContext context) {
    return LinkCardFrame(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.all(_padding),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                height: _imageSize,
                width: _imageSize * kPreviewImageAspectRatio,
                child: LinkPreviewImage(imagePath: imagePath),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: LinkCardTexts(title: url.title, url: url.url),
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}
