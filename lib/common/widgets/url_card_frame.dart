import 'package:material_ui/material_ui.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';

/// The white, rounded, tappable frame shared by the thumbnail and list cards
/// on the links screens, with the text sizes and styles both use.
class UrlCardFrame extends StatelessWidget {
  const UrlCardFrame({super.key, required this.onTap, required this.child});

  static const double titleFontSize = 16;
  static const double urlFontSize = 12;
  static const double lineHeight = 1.5;
  static const double textGap = 4;
  static const double borderRadius = 16;

  /// Height of a two-line title, the gap and a one-line URL, at the current
  /// text size.
  ///
  /// Each text's height is rounded up to a whole pixel, as Flutter does when
  /// it lays out text. Without this, a text size such as 1.15 makes the texts
  /// about 1 px taller than this height, and the card overflows.
  static double textHeightOf(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);
    final titleHeight = (textScaler.scale(titleFontSize) * lineHeight * 2)
        .ceilToDouble();
    final urlHeight = (textScaler.scale(urlFontSize) * lineHeight)
        .ceilToDouble();
    return titleHeight + textGap + urlHeight;
  }

  static TextStyle get titleStyle => TextStyle(
    fontSize: titleFontSize,
    height: lineHeight,
    fontWeight: FontWeight.w600,
    color: KeepLinksColors.current.title,
  );

  static final TextStyle urlStyle = TextStyle(
    fontSize: urlFontSize,
    height: lineHeight,
    fontWeight: FontWeight.w400,
    color: KeepLinksColors.current.textMuted,
  );

  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(borderRadius);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        boxShadow: [
          BoxShadow(
            color: KeepLinksColors.current.shadow.withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: KeepLinksColors.current.surface,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: BorderSide(color: KeepLinksColors.current.cardBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: child),
      ),
    );
  }
}
