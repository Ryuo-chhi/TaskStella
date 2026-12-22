import 'package:flutter/material.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';

/// Flat sage container wrapping hero content on Home.
///
/// Matches the shared contract in `docs/milestone-3.md` so Member B can plug in
/// shop theme scenes later without changing `HomeScreen`.
class ThemeScene extends StatelessWidget {
  const ThemeScene({super.key, this.themeAssetPath, required this.child});

  final String? themeAssetPath;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Container(
      padding: const EdgeInsets.all(AppTokens.cardPadding),
      decoration: BoxDecoration(
        color: colors.tintSage,
        borderRadius: BorderRadius.circular(AppTokens.radiusHero),
      ),
      child: child,
    );
  }
}
