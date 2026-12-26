import 'package:material_ui/material_ui.dart';
import 'package:keep_links/core/data/hive/models/app_settings.dart';

/// Every colour used by the app, one instance per [AppSkin]. Read the
/// selected skin's colours with `context.colors`.
class KeepLinksColors extends ThemeExtension<KeepLinksColors> {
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

  static KeepLinksColors of(AppSkin skin) => switch (skin) {
    AppSkin.peach => peach,
    AppSkin.sage => sage,
    AppSkin.lavender => lavender,
    AppSkin.ocean => ocean,
    AppSkin.rose => rose,
  };

  static final KeepLinksColors sage = peach._recoloured(
    primary: const Color(0xFFA7D5B5),
    accent: const Color(0xFF466B53),
  );
  static final KeepLinksColors lavender = peach._recoloured(
    primary: const Color(0xFFCEBCF9),
    accent: const Color(0xFF665785),
  );
  static final KeepLinksColors ocean = peach._recoloured(
    primary: const Color(0xFFA3CDEF),
    accent: const Color(0xFF44657F),
  );
  static final KeepLinksColors rose = peach._recoloured(
    primary: const Color(0xFFF9B0C3),
    accent: const Color(0xFF854E5C),
  );

  static const KeepLinksColors peach = KeepLinksColors(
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

  /// A skin seeded by [primary] and [accent]. Every other tinted colour keeps
  /// its lightness and takes the hue of [primary]. Status colours, white and
  /// black stay as they are.
  KeepLinksColors _recoloured({required Color primary, required Color accent}) {
    final from = HSLColor.fromColor(this.primary);
    final to = HSLColor.fromColor(primary);
    final hueShift = to.hue - from.hue;
    final saturationScale = to.saturation / from.saturation;

    Color tint(Color color) {
      final hsl = HSLColor.fromColor(color);
      return hsl
          .withHue((hsl.hue + hueShift) % 360)
          .withSaturation((hsl.saturation * saturationScale).clamp(0, 1))
          .toColor();
    }

    return KeepLinksColors(
      primary: primary,
      primaryDark: tint(primaryDark),
      secondary: tint(secondary),
      background: tint(background),
      surface: surface,
      accent: accent,
      accentStrong: tint(accentStrong),
      onAccent: onAccent,
      textPrimary: tint(textPrimary),
      textSecondary: tint(textSecondary),
      textStrong: textStrong,
      title: tint(title),
      subtitle: tint(subtitle),
      textMuted: tint(textMuted),
      textDisabled: tint(textDisabled),
      iconFaint: tint(iconFaint),
      border: tint(border),
      cardBorder: tint(cardBorder),
      divider: tint(divider),
      chipBorder: tint(chipBorder),
      dashedBorder: tint(dashedBorder),
      placeholderFill: tint(placeholderFill),
      selectedFill: tint(selectedFill),
      selectedIconFill: tint(selectedIconFill),
      folderBackLayer: tint(folderBackLayer),
      folderMiddleLayer: tint(folderMiddleLayer),
      folderLayerBorder: tint(folderLayerBorder),
      folderFrontBorder: tint(folderFrontBorder),
      error: error,
      themeError: themeError,
      danger: danger,
      dangerSurface: dangerSurface,
      dangerFill: dangerFill,
      success: success,
      shadow: tint(shadow),
      overlay: overlay,
    );
  }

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

  @override
  KeepLinksColors copyWith({
    Color? primary,
    Color? primaryDark,
    Color? secondary,
    Color? background,
    Color? surface,
    Color? accent,
    Color? accentStrong,
    Color? onAccent,
    Color? textPrimary,
    Color? textSecondary,
    Color? textStrong,
    Color? title,
    Color? subtitle,
    Color? textMuted,
    Color? textDisabled,
    Color? iconFaint,
    Color? border,
    Color? cardBorder,
    Color? divider,
    Color? chipBorder,
    Color? dashedBorder,
    Color? placeholderFill,
    Color? selectedFill,
    Color? selectedIconFill,
    Color? folderBackLayer,
    Color? folderMiddleLayer,
    Color? folderLayerBorder,
    Color? folderFrontBorder,
    Color? error,
    Color? themeError,
    Color? danger,
    Color? dangerSurface,
    Color? dangerFill,
    Color? success,
    Color? shadow,
    Color? overlay,
  }) {
    return KeepLinksColors(
      primary: primary ?? this.primary,
      primaryDark: primaryDark ?? this.primaryDark,
      secondary: secondary ?? this.secondary,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      accent: accent ?? this.accent,
      accentStrong: accentStrong ?? this.accentStrong,
      onAccent: onAccent ?? this.onAccent,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textStrong: textStrong ?? this.textStrong,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      textMuted: textMuted ?? this.textMuted,
      textDisabled: textDisabled ?? this.textDisabled,
      iconFaint: iconFaint ?? this.iconFaint,
      border: border ?? this.border,
      cardBorder: cardBorder ?? this.cardBorder,
      divider: divider ?? this.divider,
      chipBorder: chipBorder ?? this.chipBorder,
      dashedBorder: dashedBorder ?? this.dashedBorder,
      placeholderFill: placeholderFill ?? this.placeholderFill,
      selectedFill: selectedFill ?? this.selectedFill,
      selectedIconFill: selectedIconFill ?? this.selectedIconFill,
      folderBackLayer: folderBackLayer ?? this.folderBackLayer,
      folderMiddleLayer: folderMiddleLayer ?? this.folderMiddleLayer,
      folderLayerBorder: folderLayerBorder ?? this.folderLayerBorder,
      folderFrontBorder: folderFrontBorder ?? this.folderFrontBorder,
      error: error ?? this.error,
      themeError: themeError ?? this.themeError,
      danger: danger ?? this.danger,
      dangerSurface: dangerSurface ?? this.dangerSurface,
      dangerFill: dangerFill ?? this.dangerFill,
      success: success ?? this.success,
      shadow: shadow ?? this.shadow,
      overlay: overlay ?? this.overlay,
    );
  }

  @override
  KeepLinksColors lerp(KeepLinksColors? other, double t) {
    if (other == null) return this;
    Color mix(Color from, Color to) => Color.lerp(from, to, t) ?? to;

    return KeepLinksColors(
      primary: mix(primary, other.primary),
      primaryDark: mix(primaryDark, other.primaryDark),
      secondary: mix(secondary, other.secondary),
      background: mix(background, other.background),
      surface: mix(surface, other.surface),
      accent: mix(accent, other.accent),
      accentStrong: mix(accentStrong, other.accentStrong),
      onAccent: mix(onAccent, other.onAccent),
      textPrimary: mix(textPrimary, other.textPrimary),
      textSecondary: mix(textSecondary, other.textSecondary),
      textStrong: mix(textStrong, other.textStrong),
      title: mix(title, other.title),
      subtitle: mix(subtitle, other.subtitle),
      textMuted: mix(textMuted, other.textMuted),
      textDisabled: mix(textDisabled, other.textDisabled),
      iconFaint: mix(iconFaint, other.iconFaint),
      border: mix(border, other.border),
      cardBorder: mix(cardBorder, other.cardBorder),
      divider: mix(divider, other.divider),
      chipBorder: mix(chipBorder, other.chipBorder),
      dashedBorder: mix(dashedBorder, other.dashedBorder),
      placeholderFill: mix(placeholderFill, other.placeholderFill),
      selectedFill: mix(selectedFill, other.selectedFill),
      selectedIconFill: mix(selectedIconFill, other.selectedIconFill),
      folderBackLayer: mix(folderBackLayer, other.folderBackLayer),
      folderMiddleLayer: mix(folderMiddleLayer, other.folderMiddleLayer),
      folderLayerBorder: mix(folderLayerBorder, other.folderLayerBorder),
      folderFrontBorder: mix(folderFrontBorder, other.folderFrontBorder),
      error: mix(error, other.error),
      themeError: mix(themeError, other.themeError),
      danger: mix(danger, other.danger),
      dangerSurface: mix(dangerSurface, other.dangerSurface),
      dangerFill: mix(dangerFill, other.dangerFill),
      success: mix(success, other.success),
      shadow: mix(shadow, other.shadow),
      overlay: mix(overlay, other.overlay),
    );
  }
}

extension KeepLinksColorsContext on BuildContext {
  /// The colours of the selected skin.
  KeepLinksColors get colors =>
      Theme.of(this).extension<KeepLinksColors>() ?? KeepLinksColors.peach;
}
