import 'package:keep_links/features/theme/keep_links_colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:keep_links/common/widgets/url_card_frame.dart';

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
        // Flexible, so a slightly short card height trims the title instead of
        // overflowing.
        Flexible(
          child: Text(
            title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: UrlCardFrame.titleStyle(context.colors),
          ),
        ),
        const SizedBox(height: UrlCardFrame.textGap),
        Text(
          url,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: UrlCardFrame.urlStyle(context.colors),
        ),
      ],
    );
  }
}
