import 'package:flutter/material.dart';
import 'package:keep_links/features/theme/colors.dart';

/// The white, rounded, tappable frame shared by the thumbnail and list cards
/// on Home, with the text sizes and styles both use.
class LinkCardFrame extends StatelessWidget {
  const LinkCardFrame({super.key, required this.onTap, required this.child});

  static const double titleFontSize = 16;
  static const double urlFontSize = 12;
  static const double lineHeight = 1.5;
  static const double textGap = 4;
  static const double borderRadius = 16;

  /// Height of a two-line title, the gap and a one-line URL, at the current
  /// text size.
  static double textHeightOf(BuildContext context) {
    final textScaler = MediaQuery.textScalerOf(context);
    final linesHeight =
        (textScaler.scale(titleFontSize) * 2 + textScaler.scale(urlFontSize)) *
        lineHeight;
    return linesHeight + textGap;
  }

  static TextStyle get titleStyle => TextStyle(
    fontSize: titleFontSize,
    height: lineHeight,
    fontWeight: FontWeight.w600,
    color: KeepLinksColors.headerTitleColor,
  );

  static const TextStyle urlStyle = TextStyle(
    fontSize: urlFontSize,
    height: lineHeight,
    fontWeight: FontWeight.w400,
    color: Color(0xFF857B74),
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
            color: const Color(0xFF2D2926).withValues(alpha: 0.04),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: radius,
          side: const BorderSide(color: Color(0xFFF5E1D3)),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(onTap: onTap, child: child),
      ),
    );
  }
}
