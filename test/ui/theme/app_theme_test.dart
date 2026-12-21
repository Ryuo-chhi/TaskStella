import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_theme.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';

void main() {
  group('AppTokens', () {
    test('defines 8-point spacing scale and layout constants', () {
      expect(AppTokens.space4, 4.0);
      expect(AppTokens.space8, 8.0);
      expect(AppTokens.space12, 12.0);
      expect(AppTokens.space16, 16.0);
      expect(AppTokens.space24, 24.0);
      expect(AppTokens.space32, 32.0);

      expect(AppTokens.screenPadding, 20.0);
      expect(AppTokens.cardPadding, 20.0);
      expect(AppTokens.sectionGap, 28.0);
    });

    test('defines radii, motion, and accessibility minimums', () {
      expect(AppTokens.radiusInput, 20.0);
      expect(AppTokens.radiusCard, 28.0);
      expect(AppTokens.radiusHero, 32.0);
      expect(AppTokens.radiusSheet, 32.0);
      expect(AppTokens.radiusPill, 999.0);

      expect(AppTokens.durationMotion, const Duration(milliseconds: 300));
      expect(AppTokens.durationMotionShort, const Duration(milliseconds: 250));
      expect(AppTokens.durationMotionLong, const Duration(milliseconds: 1000));
      expect(AppTokens.curveMotion, Curves.easeInOut);

      expect(AppTokens.minTouchTarget, 48.0);
      expect(AppTokens.minFontSize, 12.0);
    });
  });

  group('AppColors', () {
    test(
      'creamMeadow matches all 31 Light mode tokens in 07-design-tokens',
      () {
        const colors = AppColors.creamMeadow;

        expect(colors.primary, const Color(0xFF3F6B54));
        expect(colors.primaryPressed, const Color(0xFF2F5742));
        expect(colors.onPrimary, const Color(0xFFFFFFFF));
        expect(colors.background, const Color(0xFFF2F6F3));
        expect(colors.surface, const Color(0xFFFFFFFF));
        expect(colors.textPrimary, const Color(0xFF25332C));
        expect(colors.textSecondary, const Color(0xFF5B6760));
        expect(colors.disabledFill, const Color(0xFFE5E3DC));
        expect(colors.disabledContent, const Color(0xFF8C9690));
        expect(colors.divider, const Color(0xFFE8E1D5));

        expect(colors.tintSage, const Color(0xFFDCE9D6));
        expect(colors.tintLavender, const Color(0xFFE6E0F4));
        expect(colors.tintPeach, const Color(0xFFF9DFD2));
        expect(colors.tintButter, const Color(0xFFFBEBC2));
        expect(colors.illustration, const Color(0xFFA9C6A5));

        expect(colors.accent, const Color(0xFF6B5FA3));
        expect(colors.onAccent, const Color(0xFFFFFFFF));
        expect(colors.accentOnTint, const Color(0xFF5E5296));
        expect(colors.alert, const Color(0xFFA8452F));
        expect(colors.onAlert, const Color(0xFFFFFFFF));
        expect(colors.warning, const Color(0xFF8A5A00));
        expect(colors.reward, const Color(0xFFF2B84B));
        expect(colors.onReward, const Color(0xFF25332C));

        expect(colors.scrim, const Color(0x6625332C));
        expect(colors.shadow, const Color(0x0A25332C));

        expect(colors.sceneHillLight, const Color(0xFFCFE0C8));
        expect(colors.sceneHillMid, const Color(0xFFA9C6A5));
        expect(colors.sceneHillDeep, const Color(0xFF7FA68A));
        expect(colors.sceneSun, const Color(0xFFFBEBC2));
        expect(colors.sceneMoon, const Color(0xFFFFFFFF));
        expect(colors.sceneStar, const Color(0xFFFFFFFF));
      },
    );

    test('forThemeKey resolves Cream Meadow variants and unknown fallback', () {
      expect(AppColors.forThemeKey('cream_meadow'), AppColors.creamMeadow);
      expect(AppColors.forThemeKey('Cream Meadow'), AppColors.creamMeadow);
      expect(
        AppColors.forThemeKey('assets/themes/cream_meadow.png'),
        AppColors.creamMeadow,
      );
      expect(AppColors.forThemeKey('unknown_theme'), AppColors.creamMeadow);
    });

    test('copyWith overrides targeted fields and preserves others', () {
      final updated = AppColors.creamMeadow.copyWith(
        primary: const Color(0xFF000000),
        background: const Color(0xFF111111),
      );

      expect(updated.primary, const Color(0xFF000000));
      expect(updated.background, const Color(0xFF111111));
      expect(updated.surface, AppColors.creamMeadow.surface);
      expect(updated.reward, AppColors.creamMeadow.reward);
      expect(updated, isNot(AppColors.creamMeadow));
    });

    test('lerp interpolates colors and handles non-AppColors other', () {
      final target = AppColors.creamMeadow.copyWith(
        primary: const Color(0xFF000000),
        background: const Color(0xFF000000),
      );

      expect(AppColors.creamMeadow.lerp(null, 0.5), AppColors.creamMeadow);
      expect(AppColors.creamMeadow.lerp(target, 0.0), AppColors.creamMeadow);
      expect(AppColors.creamMeadow.lerp(target, 1.0), target);

      final mid = AppColors.creamMeadow.lerp(target, 0.5);
      expect(
        mid.primary,
        Color.lerp(AppColors.creamMeadow.primary, target.primary, 0.5),
      );
      expect(
        mid.background,
        Color.lerp(AppColors.creamMeadow.background, target.background, 0.5),
      );
    });

    test('equality and hashCode match identical values', () {
      final copy = AppColors.creamMeadow.copyWith();
      expect(copy, AppColors.creamMeadow);
      expect(copy.hashCode, AppColors.creamMeadow.hashCode);
    });
  });

  group('AppTheme', () {
    test('build maps colors, shapes, and text styles from tokens', () {
      final theme = AppTheme.build();
      const colors = AppColors.creamMeadow;

      expect(theme.useMaterial3, isTrue);
      expect(theme.scaffoldBackgroundColor, colors.background);
      expect(theme.dividerColor, colors.divider);

      expect(theme.colorScheme.primary, colors.primary);
      expect(theme.colorScheme.onPrimary, colors.onPrimary);
      expect(theme.colorScheme.secondary, colors.accent);
      expect(theme.colorScheme.onSecondary, colors.onAccent);
      expect(theme.colorScheme.error, colors.alert);
      expect(theme.colorScheme.onError, colors.onAlert);
      expect(theme.colorScheme.surface, colors.surface);
      expect(theme.colorScheme.onSurface, colors.textPrimary);
      expect(theme.colorScheme.onSurfaceVariant, colors.textSecondary);
      expect(theme.colorScheme.outline, colors.divider);

      expect(theme.cardTheme.color, colors.surface);
      expect(theme.cardTheme.elevation, 0);
      expect(theme.cardTheme.margin, EdgeInsets.zero);
      final cardShape = theme.cardTheme.shape! as RoundedRectangleBorder;
      expect(
        cardShape.borderRadius,
        BorderRadius.circular(AppTokens.radiusCard),
      );

      expect(theme.inputDecorationTheme.filled, isTrue);
      expect(theme.inputDecorationTheme.fillColor, colors.surface);
      expect(
        theme.inputDecorationTheme.contentPadding,
        const EdgeInsets.all(AppTokens.space16),
      );

      expect(theme.bottomSheetTheme.backgroundColor, colors.surface);
      expect(theme.bottomSheetTheme.modalBarrierColor, colors.scrim);
      expect(theme.dialogTheme.backgroundColor, colors.surface);
      expect(theme.extension<AppColors>(), colors);

      final textTheme = theme.textTheme;
      expect(textTheme.displayLarge?.fontSize, 56.0);
      expect(textTheme.displayLarge?.fontWeight, FontWeight.w700);
      expect(textTheme.displayLarge?.color, colors.textPrimary);

      expect(textTheme.headlineLarge?.fontSize, 28.0);
      expect(textTheme.headlineLarge?.fontWeight, FontWeight.w600);

      expect(textTheme.displaySmall?.fontSize, 28.0);
      expect(textTheme.displaySmall?.fontWeight, FontWeight.w600);

      expect(textTheme.titleMedium?.fontSize, 18.0);
      expect(textTheme.titleMedium?.fontWeight, FontWeight.w600);

      expect(textTheme.titleSmall?.fontSize, 16.0);
      expect(textTheme.titleSmall?.fontWeight, FontWeight.w600);

      expect(textTheme.bodyMedium?.fontSize, 15.0);
      expect(textTheme.bodyMedium?.fontWeight, FontWeight.w400);
      expect(textTheme.bodyMedium?.height, 1.5);

      expect(textTheme.bodySmall?.fontSize, 13.0);
      expect(textTheme.bodySmall?.color, colors.textSecondary);

      expect(textTheme.labelLarge?.fontSize, 16.0);
      expect(textTheme.labelLarge?.fontWeight, FontWeight.w600);
      expect(textTheme.labelLarge?.color, colors.onPrimary);

      expect(textTheme.labelMedium?.fontSize, 13.0);
      expect(textTheme.labelMedium?.fontWeight, FontWeight.w600);
      expect(textTheme.labelMedium?.color, colors.primary);

      expect(textTheme.labelSmall?.fontSize, 12.0);
      expect(textTheme.labelSmall?.fontWeight, FontWeight.w600);

      final definedSizes = <double?>[
        textTheme.displayLarge?.fontSize,
        textTheme.headlineLarge?.fontSize,
        textTheme.displaySmall?.fontSize,
        textTheme.titleMedium?.fontSize,
        textTheme.titleSmall?.fontSize,
        textTheme.bodyMedium?.fontSize,
        textTheme.bodySmall?.fontSize,
        textTheme.labelLarge?.fontSize,
        textTheme.labelMedium?.fontSize,
        textTheme.labelSmall?.fontSize,
      ];
      for (final size in definedSizes) {
        expect(size, greaterThanOrEqualTo(AppTokens.minFontSize));
      }
    });

    test('light builds default Cream Meadow ThemeData', () {
      final lightTheme = AppTheme.light();
      final defaultTheme = AppTheme.build();
      expect(lightTheme.extension<AppColors>(), AppColors.creamMeadow);
      expect(
        lightTheme.scaffoldBackgroundColor,
        defaultTheme.scaffoldBackgroundColor,
      );
      expect(lightTheme.colorScheme.primary, defaultTheme.colorScheme.primary);
    });

    test('fromThemeKey builds ThemeData with resolved AppColors', () {
      final theme = AppTheme.fromThemeKey('Cream Meadow');
      expect(theme.extension<AppColors>(), AppColors.creamMeadow);
    });

    testWidgets('AppColors.of(context) provides theme colors in widget tree', (
      tester,
    ) async {
      late AppColors resolvedColors;
      late Color scaffoldColor;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(),
          home: Builder(
            builder: (context) {
              resolvedColors = AppColors.of(context);
              scaffoldColor = Theme.of(context).scaffoldBackgroundColor;
              return const Scaffold(body: SizedBox.shrink());
            },
          ),
        ),
      );

      expect(resolvedColors, AppColors.creamMeadow);
      expect(scaffoldColor, AppColors.creamMeadow.background);
    });
  });
}
