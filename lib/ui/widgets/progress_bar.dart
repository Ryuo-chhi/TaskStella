import 'package:flutter/material.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';

/// Rounded horizontal progress bar with an optional text label below it.
class ProgressBar extends StatelessWidget {
  const ProgressBar({super.key, required this.ratio, this.label});

  final double ratio;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    // Clamp keeps the bar safely between 0% and 100%.
    final clampedRatio = ratio.clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
          child: LinearProgressIndicator(
            value: clampedRatio,
            minHeight: AppTokens.space8,
            backgroundColor: colors.divider,
            valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
          ),
        ),
        if (label != null) ...[
          const SizedBox(height: AppTokens.space4),
          Text(label!, style: textTheme.bodySmall),
        ],
      ],
    );
  }
}
