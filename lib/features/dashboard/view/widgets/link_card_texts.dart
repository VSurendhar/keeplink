import 'package:flutter/material.dart';
import 'package:keep_links/features/dashboard/view/widgets/link_card_frame.dart';

/// A link's title, at most two lines, above its URL, one line. Both end with
/// an ellipsis when they don't fit.
class LinkCardTexts extends StatelessWidget {
  const LinkCardTexts({super.key, required this.title, required this.url});

  final String title;
  final String url;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Flexible, so the title can lose a pixel when the card's computed
        // height is slightly short for the device's font, instead of the
        // card overflowing.
        Flexible(
          child: Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: LinkCardFrame.titleStyle,
          ),
        ),
        const SizedBox(height: LinkCardFrame.textGap),
        Text(
          url,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: LinkCardFrame.urlStyle,
        ),
      ],
    );
  }
}
