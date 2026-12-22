import 'package:flutter/material.dart';
import 'package:task_stella/ui/theme/app_colors.dart';

/// Displays a bundled theme background (`.png`, `.jpg`, or looping `.gif`).
///
/// Falls back cleanly to a soft theme-colored gradient if [themeAssetPath] is
/// null, empty, or fails to load, so the UI never crashes offline.
class ThemeScene extends StatelessWidget {
  final String? themeAssetPath;
  final double height;
  final bool isNight;
  final BorderRadius? borderRadius;
  final Widget? child;
  
  const ThemeScene({
    super.key,
    this.themeAssetPath,
    this.height = 140.0,
    this.isNight = false,
    this.borderRadius,
    this.child,
  });


  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final hasAsset =
        themeAssetPath != null && themeAssetPath!.trim().isNotEmpty;

    final scene = SizedBox(
      height: height,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (hasAsset)
            Image.asset(
              themeAssetPath!,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  _buildFallback(colors),
            )
          else
            _buildFallback(colors),
          ?child,
        ],
      ),
    );

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: scene);
    }
    return scene;
  }

  Widget _buildFallback(AppColors colors) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: isNight
              ? [colors.tintLavender, colors.sceneHillMid]
              : [colors.background, colors.sceneHillLight],
        ),
      ),
    );
  }
}