import 'dart:ui';

/// Every colour used by the app. To change the skin, create another instance
/// next to [classic] and point [current] at it.
class KeepLinksColors {
  const KeepLinksColors({
    required this.primary,
    required this.primaryDark,
    required this.secondary,
    required this.background,
    required this.surface,
    required this.accent,
    required this.accentStrong,
    required this.onAccent,
    required this.textPrimary,
    required this.textSecondary,
    required this.textStrong,
    required this.title,
    required this.subtitle,
    required this.textMuted,
    required this.textDisabled,
    required this.iconFaint,
    required this.border,
    required this.cardBorder,
    required this.divider,
    required this.chipBorder,
    required this.dashedBorder,
    required this.placeholderFill,
    required this.selectedFill,
    required this.selectedIconFill,
    required this.folderBackLayer,
    required this.folderMiddleLayer,
    required this.folderLayerBorder,
    required this.folderFrontBorder,
    required this.error,
    required this.themeError,
    required this.danger,
    required this.dangerSurface,
    required this.dangerFill,
    required this.success,
    required this.shadow,
    required this.overlay,
  });

  /// The skin the whole app is painted with.
  static const KeepLinksColors current = classic;

  static const KeepLinksColors classic = KeepLinksColors(
    primary: Color(0xFFFFB38E),
    primaryDark: Color(0xFFE28A63),
    secondary: Color(0xFFFBF2ED),
    background: Color(0xFFFFF8F5),
    surface: Color(0xFFFFFFFF),
    accent: Color(0xFF895032),
    accentStrong: Color(0xFF7A4326),
    onAccent: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF2D2926),
    textSecondary: Color(0xFF362F2D),
    textStrong: Color(0xFF000000),
    title: Color(0xFF1E1B18),
    subtitle: Color(0xFF52443D),
    textMuted: Color(0xFF857B74),
    textDisabled: Color(0xFF9E8E85),
    iconFaint: Color(0xFFD7C2B9),
    border: Color(0xFFE0D5CE),
    cardBorder: Color(0xFFF5E1D3),
    divider: Color(0xFFEDE5DF),
    chipBorder: Color(0xFFF0E8E2),
    dashedBorder: Color(0xFFE2D6CF),
    placeholderFill: Color(0xFFF5EDE8),
    selectedFill: Color(0xFFFAF0E8),
    selectedIconFill: Color(0xFFFFE4CC),
    folderBackLayer: Color(0xFFF8E3D0),
    folderMiddleLayer: Color(0xFFFCEEDF),
    folderLayerBorder: Color(0xFFF1D5BC),
    folderFrontBorder: Color(0xFFE8C9A8),
    error: Color(0xFFBA1A1A),
    themeError: Color(0xFFF44336),
    danger: Color(0xFFC83838),
    dangerSurface: Color(0xFFFFF5F3),
    dangerFill: Color(0xFFFDE4E1),
    success: Color(0xFF2E7D32),
    shadow: Color(0xFF2D2926),
    overlay: Color(0xFF000000),
  );

  // Brand.
  final Color primary;
  final Color primaryDark;
  final Color secondary;

  // Surfaces.
  final Color background;
  final Color surface;

  // Actions: buttons, links and highlighted icons.
  final Color accent;
  final Color accentStrong;
  final Color onAccent;

  // Text and icons.
  final Color textPrimary;
  final Color textSecondary;
  final Color textStrong;
  final Color title;
  final Color subtitle;
  final Color textMuted;
  final Color textDisabled;
  final Color iconFaint;

  // Borders and dividers.
  final Color border;
  final Color cardBorder;
  final Color divider;
  final Color chipBorder;
  final Color dashedBorder;

  // Fills.
  final Color placeholderFill;
  final Color selectedFill;
  final Color selectedIconFill;

  // Folder artwork.
  final Color folderBackLayer;
  final Color folderMiddleLayer;
  final Color folderLayerBorder;
  final Color folderFrontBorder;

  // Status.
  final Color error;
  final Color themeError;
  final Color danger;
  final Color dangerSurface;
  final Color dangerFill;
  final Color success;

  // Drawn with transparency.
  final Color shadow;
  final Color overlay;
}
