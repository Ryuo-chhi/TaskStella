import 'package:flutter/material.dart';

/// Role-based color tokens for TaskStella themes.
///
/// Colors are named by semantic role rather than visual appearance so themes
/// can be swapped at runtime without modifying widget code.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.primary,
    required this.primaryPressed,
    required this.onPrimary,
    required this.background,
    required this.surface,
    required this.textPrimary,
    required this.textSecondary,
    required this.disabledFill,
    required this.disabledContent,
    required this.divider,
    required this.tintSage,
    required this.tintLavender,
    required this.tintPeach,
    required this.tintButter,
    required this.illustration,
    required this.accent,
    required this.onAccent,
    required this.accentOnTint,
    required this.alert,
    required this.onAlert,
    required this.warning,
    required this.reward,
    required this.onReward,
    required this.scrim,
    required this.shadow,
    required this.sceneHillLight,
    required this.sceneHillMid,
    required this.sceneHillDeep,
    required this.sceneSun,
    required this.sceneMoon,
    required this.sceneStar,
  });

  // Core and surface.
  final Color primary;
  final Color primaryPressed;
  final Color onPrimary;
  final Color background;
  final Color surface;
  final Color textPrimary;
  final Color textSecondary;
  final Color disabledFill;
  final Color disabledContent;
  final Color divider;

  // Tints and illustration.
  final Color tintSage;
  final Color tintLavender;
  final Color tintPeach;
  final Color tintButter;
  final Color illustration;

  // Accent, alert, warning, reward.
  final Color accent;
  final Color onAccent;
  final Color accentOnTint;
  final Color alert;
  final Color onAlert;
  final Color warning;
  final Color reward;
  final Color onReward;

  // Overlays and depth.
  final Color scrim;
  final Color shadow;

  // Theme scene.
  final Color sceneHillLight;
  final Color sceneHillMid;
  final Color sceneHillDeep;
  final Color sceneSun;
  final Color sceneMoon;
  final Color sceneStar;

  /// Default starter theme key matching the Cream Meadow palette.
  static const String defaultThemeKey = 'cream_meadow';

  /// Default Light mode palette (Cream Meadow) synced with `07-design-tokens.md`.
  static const AppColors creamMeadow = AppColors(
    primary: Color(0xFF3F6B54),
    primaryPressed: Color(0xFF2F5742),
    onPrimary: Color(0xFFFFFFFF),
    background: Color(0xFFFBF5EC),
    surface: Color(0xFFFFFFFF),
    textPrimary: Color(0xFF25332C),
    textSecondary: Color(0xFF5B6760),
    disabledFill: Color(0xFFE5E3DC),
    disabledContent: Color(0xFF8C9690),
    divider: Color(0xFFE8E1D5),
    tintSage: Color(0xFFDCE9D6),
    tintLavender: Color(0xFFE6E0F4),
    tintPeach: Color(0xFFF9DFD2),
    tintButter: Color(0xFFFBEBC2),
    illustration: Color(0xFFA9C6A5),
    accent: Color(0xFF6B5FA3),
    onAccent: Color(0xFFFFFFFF),
    accentOnTint: Color(0xFF5E5296),
    alert: Color(0xFFA8452F),
    onAlert: Color(0xFFFFFFFF),
    warning: Color(0xFF8A5A00),
    reward: Color(0xFFF2B84B),
    onReward: Color(0xFF25332C),
    scrim: Color(0x6625332C),
    shadow: Color(0x0A25332C),
    sceneHillLight: Color(0xFFCFE0C8),
    sceneHillMid: Color(0xFFA9C6A5),
    sceneHillDeep: Color(0xFF7FA68A),
    sceneSun: Color(0xFFFBEBC2),
    sceneMoon: Color(0xFFFFFFFF),
    sceneStar: Color(0xFFFFFFFF),
  );

  /// Resolves a theme key or asset path to a contrast-verified [AppColors].
  ///
  /// Falls back to [creamMeadow] for unknown keys until additional themes ship.
  static AppColors forThemeKey(String key) {
    final normalized = key.trim().toLowerCase().replaceAll(' ', '_');
    if (normalized == defaultThemeKey || normalized.contains(defaultThemeKey)) {
      return creamMeadow;
    }
    return creamMeadow;
  }

  /// Convenience accessor for reading [AppColors] from [BuildContext].
  static AppColors of(BuildContext context) {
    return Theme.of(context).extension<AppColors>() ?? creamMeadow;
  }

  @override
  AppColors copyWith({
    Color? primary,
    Color? primaryPressed,
    Color? onPrimary,
    Color? background,
    Color? surface,
    Color? textPrimary,
    Color? textSecondary,
    Color? disabledFill,
    Color? disabledContent,
    Color? divider,
    Color? tintSage,
    Color? tintLavender,
    Color? tintPeach,
    Color? tintButter,
    Color? illustration,
    Color? accent,
    Color? onAccent,
    Color? accentOnTint,
    Color? alert,
    Color? onAlert,
    Color? warning,
    Color? reward,
    Color? onReward,
    Color? scrim,
    Color? shadow,
    Color? sceneHillLight,
    Color? sceneHillMid,
    Color? sceneHillDeep,
    Color? sceneSun,
    Color? sceneMoon,
    Color? sceneStar,
  }) {
    return AppColors(
      primary: primary ?? this.primary,
      primaryPressed: primaryPressed ?? this.primaryPressed,
      onPrimary: onPrimary ?? this.onPrimary,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      disabledFill: disabledFill ?? this.disabledFill,
      disabledContent: disabledContent ?? this.disabledContent,
      divider: divider ?? this.divider,
      tintSage: tintSage ?? this.tintSage,
      tintLavender: tintLavender ?? this.tintLavender,
      tintPeach: tintPeach ?? this.tintPeach,
      tintButter: tintButter ?? this.tintButter,
      illustration: illustration ?? this.illustration,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      accentOnTint: accentOnTint ?? this.accentOnTint,
      alert: alert ?? this.alert,
      onAlert: onAlert ?? this.onAlert,
      warning: warning ?? this.warning,
      reward: reward ?? this.reward,
      onReward: onReward ?? this.onReward,
      scrim: scrim ?? this.scrim,
      shadow: shadow ?? this.shadow,
      sceneHillLight: sceneHillLight ?? this.sceneHillLight,
      sceneHillMid: sceneHillMid ?? this.sceneHillMid,
      sceneHillDeep: sceneHillDeep ?? this.sceneHillDeep,
      sceneSun: sceneSun ?? this.sceneSun,
      sceneMoon: sceneMoon ?? this.sceneMoon,
      sceneStar: sceneStar ?? this.sceneStar,
    );
  }

  @override
  AppColors lerp(ThemeExtension<AppColors>? other, double t) {
    if (other is! AppColors) {
      return this;
    }
    return AppColors(
      primary: Color.lerp(primary, other.primary, t) ?? primary,
      primaryPressed:
          Color.lerp(primaryPressed, other.primaryPressed, t) ?? primaryPressed,
      onPrimary: Color.lerp(onPrimary, other.onPrimary, t) ?? onPrimary,
      background: Color.lerp(background, other.background, t) ?? background,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
      textSecondary:
          Color.lerp(textSecondary, other.textSecondary, t) ?? textSecondary,
      disabledFill:
          Color.lerp(disabledFill, other.disabledFill, t) ?? disabledFill,
      disabledContent:
          Color.lerp(disabledContent, other.disabledContent, t) ??
          disabledContent,
      divider: Color.lerp(divider, other.divider, t) ?? divider,
      tintSage: Color.lerp(tintSage, other.tintSage, t) ?? tintSage,
      tintLavender:
          Color.lerp(tintLavender, other.tintLavender, t) ?? tintLavender,
      tintPeach: Color.lerp(tintPeach, other.tintPeach, t) ?? tintPeach,
      tintButter: Color.lerp(tintButter, other.tintButter, t) ?? tintButter,
      illustration:
          Color.lerp(illustration, other.illustration, t) ?? illustration,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      onAccent: Color.lerp(onAccent, other.onAccent, t) ?? onAccent,
      accentOnTint:
          Color.lerp(accentOnTint, other.accentOnTint, t) ?? accentOnTint,
      alert: Color.lerp(alert, other.alert, t) ?? alert,
      onAlert: Color.lerp(onAlert, other.onAlert, t) ?? onAlert,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      reward: Color.lerp(reward, other.reward, t) ?? reward,
      onReward: Color.lerp(onReward, other.onReward, t) ?? onReward,
      scrim: Color.lerp(scrim, other.scrim, t) ?? scrim,
      shadow: Color.lerp(shadow, other.shadow, t) ?? shadow,
      sceneHillLight:
          Color.lerp(sceneHillLight, other.sceneHillLight, t) ?? sceneHillLight,
      sceneHillMid:
          Color.lerp(sceneHillMid, other.sceneHillMid, t) ?? sceneHillMid,
      sceneHillDeep:
          Color.lerp(sceneHillDeep, other.sceneHillDeep, t) ?? sceneHillDeep,
      sceneSun: Color.lerp(sceneSun, other.sceneSun, t) ?? sceneSun,
      sceneMoon: Color.lerp(sceneMoon, other.sceneMoon, t) ?? sceneMoon,
      sceneStar: Color.lerp(sceneStar, other.sceneStar, t) ?? sceneStar,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) {
      return true;
    }
    return other is AppColors &&
        other.primary == primary &&
        other.primaryPressed == primaryPressed &&
        other.onPrimary == onPrimary &&
        other.background == background &&
        other.surface == surface &&
        other.textPrimary == textPrimary &&
        other.textSecondary == textSecondary &&
        other.disabledFill == disabledFill &&
        other.disabledContent == disabledContent &&
        other.divider == divider &&
        other.tintSage == tintSage &&
        other.tintLavender == tintLavender &&
        other.tintPeach == tintPeach &&
        other.tintButter == tintButter &&
        other.illustration == illustration &&
        other.accent == accent &&
        other.onAccent == onAccent &&
        other.accentOnTint == accentOnTint &&
        other.alert == alert &&
        other.onAlert == onAlert &&
        other.warning == warning &&
        other.reward == reward &&
        other.onReward == onReward &&
        other.scrim == scrim &&
        other.shadow == shadow &&
        other.sceneHillLight == sceneHillLight &&
        other.sceneHillMid == sceneHillMid &&
        other.sceneHillDeep == sceneHillDeep &&
        other.sceneSun == sceneSun &&
        other.sceneMoon == sceneMoon &&
        other.sceneStar == sceneStar;
  }

  @override
  int get hashCode => Object.hashAll(<Object?>[
    primary,
    primaryPressed,
    onPrimary,
    background,
    surface,
    textPrimary,
    textSecondary,
    disabledFill,
    disabledContent,
    divider,
    tintSage,
    tintLavender,
    tintPeach,
    tintButter,
    illustration,
    accent,
    onAccent,
    accentOnTint,
    alert,
    onAlert,
    warning,
    reward,
    onReward,
    scrim,
    shadow,
    sceneHillLight,
    sceneHillMid,
    sceneHillDeep,
    sceneSun,
    sceneMoon,
    sceneStar,
  ]);
}
