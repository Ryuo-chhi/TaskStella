import 'package:flutter/material.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';
import 'package:task_stella/ui/widgets/companion_view.dart';
import 'package:task_stella/ui/widgets/primary_button.dart';
import 'package:task_stella/ui/widgets/theme_scene.dart';

/// Flat sage Focus quick-start hero card matching the Home layout.
class HeroCard extends StatelessWidget {
  const HeroCard({
    super.key,
    required this.onStartFocus,
    this.avatarAssetPath,
    this.themeAssetPath,
  });

  final VoidCallback onStartFocus;
  final String? avatarAssetPath;
  final String? themeAssetPath;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ThemeScene(
      themeAssetPath: themeAssetPath,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Ready to focus?', style: textTheme.titleMedium),
                const SizedBox(height: AppTokens.space4),
                Text(
                  'Boost your streak and earn coins',
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: AppTokens.space16),
                PrimaryButton(
                  label: 'Start focus',
                  isFullWidth: false,
                  isCompact: true,
                  onPressed: onStartFocus,
                ),
              ],
            ),
          ),
          const SizedBox(width: AppTokens.space12),
          CompanionView(
            avatarAssetPath: avatarAssetPath,
            size: AppTokens.space32 * 2.75,
          ),
        ],
      ),
    );
  }
}
