import 'package:flutter/material.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';

/// Builds [ThemeData] from a role-based [AppColors] palette and [AppTokens].
abstract final class AppTheme {
  /// Builds a Material 3 light theme using [colors] and an optional [fontFamily].
  static ThemeData build({
    AppColors colors = AppColors.creamMeadow,
    String? fontFamily,
  }) {
    final colorScheme = ColorScheme.light(
      primary: colors.primary,
      onPrimary: colors.onPrimary,
      secondary: colors.accent,
      onSecondary: colors.onAccent,
      error: colors.alert,
      onError: colors.onAlert,
      surface: colors.surface,
      onSurface: colors.textPrimary,
      onSurfaceVariant: colors.textSecondary,
      outline: colors.divider,
      scrim: colors.scrim,
      shadow: colors.shadow,
    );

    final inputBorderRadius = BorderRadius.circular(AppTokens.radiusInput);

    return ThemeData(
      useMaterial3: true,
      fontFamily: fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.background,
      dividerColor: colors.divider,
      textTheme: _buildTextTheme(colors, fontFamily),
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        hintStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 13.0,
          fontWeight: FontWeight.w400,
          color: colors.textSecondary,
        ),
        errorStyle: TextStyle(
          fontFamily: fontFamily,
          fontSize: 13.0,
          fontWeight: FontWeight.w400,
          color: colors.alert,
        ),
        contentPadding: const EdgeInsets.all(AppTokens.space16),
        border: OutlineInputBorder(
          borderRadius: inputBorderRadius,
          borderSide: BorderSide(color: colors.divider),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: inputBorderRadius,
          borderSide: BorderSide(color: colors.divider),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: inputBorderRadius,
          borderSide: BorderSide(color: colors.primary, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: inputBorderRadius,
          borderSide: BorderSide(color: colors.alert),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: inputBorderRadius,
          borderSide: BorderSide(color: colors.alert, width: 1.5),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: inputBorderRadius,
          borderSide: BorderSide(color: colors.disabledFill),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface,
        modalBarrierColor: colors.scrim,
        elevation: 0,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppTokens.radiusSheet),
          ),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colors.divider,
        thickness: 1,
        space: 1,
      ),
      extensions: <ThemeExtension<dynamic>>[colors],
    );
  }

  /// Convenience builder for the default Light mode (Cream Meadow) theme.
  static ThemeData light({String? fontFamily}) {
    return build(colors: AppColors.creamMeadow, fontFamily: fontFamily);
  }

  /// Convenience builder resolving a catalog theme key or asset path.
  static ThemeData fromThemeKey(String key, {String? fontFamily}) {
    return build(colors: AppColors.forThemeKey(key), fontFamily: fontFamily);
  }

  static TextTheme _buildTextTheme(AppColors colors, String? fontFamily) {
    return TextTheme(
      // bigNumber (56 sp Bold)
      displayLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 56.0,
        fontWeight: FontWeight.w700,
        color: colors.textPrimary,
      ),
      // hero (28 sp SemiBold)
      headlineLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 28.0,
        fontWeight: FontWeight.w600,
        color: colors.textPrimary,
      ),
      // hero alias
      displaySmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 28.0,
        fontWeight: FontWeight.w600,
        color: colors.textPrimary,
      ),
      // sectionTitle (18 sp SemiBold)
      titleMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 18.0,
        fontWeight: FontWeight.w600,
        color: colors.textPrimary,
      ),
      // card title (16 sp SemiBold)
      titleSmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 16.0,
        fontWeight: FontWeight.w600,
        color: colors.textPrimary,
      ),
      // body (15 sp Regular, line height 1.5)
      bodyMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 15.0,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: colors.textPrimary,
      ),
      // caption (13 sp Regular)
      bodySmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: 13.0,
        fontWeight: FontWeight.w400,
        color: colors.textSecondary,
      ),
      // button (16 sp SemiBold)
      labelLarge: TextStyle(
        fontFamily: fontFamily,
        fontSize: 16.0,
        fontWeight: FontWeight.w600,
        color: colors.onPrimary,
      ),
      // link (13 sp SemiBold)
      labelMedium: TextStyle(
        fontFamily: fontFamily,
        fontSize: 13.0,
        fontWeight: FontWeight.w600,
        color: colors.primary,
      ),
      // badges / nav labels (12 sp minimum)
      labelSmall: TextStyle(
        fontFamily: fontFamily,
        fontSize: AppTokens.minFontSize,
        fontWeight: FontWeight.w600,
        color: colors.textSecondary,
      ),
    );
  }
}
