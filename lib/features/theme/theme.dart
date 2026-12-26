import 'package:flutter/services.dart';
import 'package:keep_links/features/theme/keep_links_colors.dart';
import 'package:material_ui/material_ui.dart';

class KeepLinksTheme {
  /// Paints the Android navigation bar in the app background colour. It needs
  /// dark icons, because that colour is light.
  static SystemUiOverlayStyle systemOverlayStyle(KeepLinksColors colors) =>
      SystemUiOverlayStyle(
        systemNavigationBarColor: colors.background,
        systemNavigationBarIconBrightness: Brightness.dark,
      );

  static ThemeData light(KeepLinksColors colors) {
    return ThemeData(
      useMaterial3: true,

      colorScheme: ColorScheme(
        brightness: Brightness.light,
        primary: colors.primary,
        onPrimary: colors.onAccent,

        secondary: colors.secondary,
        onSecondary: colors.textPrimary,

        error: colors.themeError,
        onError: colors.onAccent,

        surface: colors.background,
        onSurface: colors.textPrimary,
      ),

      scaffoldBackgroundColor: colors.background,
      extensions: [colors],
    );
  }
}
