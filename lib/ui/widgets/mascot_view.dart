import 'package:flutter/material.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';

enum MascotMood { idle, studying, cheering, sleeping }

class MascotView extends StatelessWidget {
  final String? avatarAssetPath;
  final MascotMood mood;
  final double size;
  final bool showMoodLabel;

  const MascotView({
    super.key,
    this.avatarAssetPath,
    this.mood = MascotMood.idle,
    this.size = 96.0,
    this.showMoodLabel = false,
  });

  String _moodCaption(MascotMood mood) {
    return switch (mood) {
      MascotMood.idle => 'ready',
      MascotMood.studying => 'studying',
      MascotMood.cheering => 'cheering',
      MascotMood.sleeping => 'paused',
    };
  }

  IconData _fallbackIcon(MascotMood mood) {
    return switch (mood) {
      MascotMood.idle => Icons.eco_rounded,
      MascotMood.studying => Icons.headphones_rounded,
      MascotMood.cheering => Icons.star_outline_rounded,
      MascotMood.sleeping => Icons.bedtime_outlined,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    final avatarCircle = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: colors.tintSage,
        shape: BoxShape.circle,
        border: Border.all(color: colors.surface, width: 3),
      ),
      child: ClipOval(
        child: avatarAssetPath != null && avatarAssetPath!.trim().isNotEmpty
            ? Image.asset(
                avatarAssetPath!,
                width: size,
                height: size,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) =>
                    _buildFallback(colors),
              )
            : _buildFallback(colors),
      ),
    );

    if (!showMoodLabel) {
      return avatarCircle;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        avatarCircle,
        const SizedBox(height: AppTokens.space8),
        Text(_moodCaption(mood), style: textTheme.bodySmall),
      ],
    );
  }

  Widget _buildFallback(AppColors colors) {
    return Container(
      color: colors.divider,
      alignment: Alignment.center,
      child: Icon(
        _fallbackIcon(mood),
        size: size * 0.42,
        color: colors.textSecondary,
      ),
    );
  }
}
