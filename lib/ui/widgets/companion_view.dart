import 'package:flutter/material.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';

/// Displays the equipped companion mascot inside a soft circular badge.
///
/// Matches the shared contract in `docs/milestone-3.md` so Member B can swap in
/// shop companion assets later without changing `HomeScreen`.
class CompanionView extends StatelessWidget {
  const CompanionView({
    super.key,
    this.avatarAssetPath,
    this.mood,
    this.size = AppTokens.space32 * 2.5,
  });

  static const String defaultAvatarAsset = 'assets/mascots/Mascot.png';

  final String? avatarAssetPath;
  final String? mood;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(AppTokens.space8),
      decoration: BoxDecoration(color: colors.surface, shape: BoxShape.circle),
      child: Image.asset(
        avatarAssetPath ?? defaultAvatarAsset,
        // fit: BoxFit.contain,
        // // excludeFromSemantics: true,
      ),
    );
  }
}
