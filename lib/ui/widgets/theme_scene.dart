import 'package:flutter/material.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';

/// Displays a bundled theme background (`.png`, `.jpg`, or looping `.gif`).
///
/// Works in both fixed-height banners/previews (when [height] is provided) and
/// intrinsic hero cards like `HomeScreen`'s `HeroCard` (when [height] is null).
/// Falls back cleanly to a soft theme-colored surface/gradient if
/// [themeAssetPath] is null, empty, or fails to load.
class ThemeScene extends StatelessWidget {
  final String? themeAssetPath;
  final double? height;
  final bool isNight;
  final BorderRadius? borderRadius;
  final EdgeInsetsGeometry? padding;
  final Widget? child;

  const ThemeScene({
    super.key,
    this.themeAssetPath,
    this.height,
    this.isNight = false,
    this.borderRadius,
    this.padding,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final hasAsset =
        themeAssetPath != null && themeAssetPath!.trim().isNotEmpty;

    final background = hasAsset
        ? Image.asset(
            themeAssetPath!,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) =>
                _buildFallback(colors),
          )
        : _buildFallback(colors);

    if (height != null) {
      final scene = SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [background, ?child],
        ),
      );
      if (borderRadius != null) {
        return ClipRRect(borderRadius: borderRadius!, child: scene);
      }
      return scene;
    }

    // Intrinsic height mode (used by HomeScreen HeroCard).
    return ClipRRect(
      borderRadius:
          borderRadius ?? BorderRadius.circular(AppTokens.radiusHero),
      child: Stack(
        children: [
          Positioned.fill(child: background),
          if (child != null)
            Padding(
              padding: padding ?? const EdgeInsets.all(AppTokens.cardPadding),
              child: child,
            ),
        ],
      ),
    );
  }

  Widget _buildFallback(AppColors colors) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isNight
              ? [colors.tintLavender, colors.sceneHillMid]
              : [colors.tintSage, colors.sceneHillLight],
        ),
      ),
    );
  }
}
