import 'package:flutter/material.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';

/// Circular countdown ring used on `FocusTimerScreen`.
///
/// Uses Flutter's built-in [CircularProgressIndicator] inside a [Stack] with
/// a bold `MM:SS` readout (`displayLarge`) and a [subLabel] caption.
class ProgressRing extends StatelessWidget {
  final double progress;
  final String timeLabel;
  final String subLabel;
  final double size;
  final double strokeWidth;
  
  const ProgressRing({
    super.key,
    required this.progress,
    required this.timeLabel,
    this.subLabel = 'remaining',
    this.size = 240.0,
    this.strokeWidth = 14.0,
  });


  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final clampedProgress = progress.clamp(0.0, 1.0);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          SizedBox.expand(
            child: CircularProgressIndicator(
              value: clampedProgress,
              strokeWidth: strokeWidth,
              backgroundColor: colors.divider,
              color: colors.primary,
              strokeCap: StrokeCap.round,
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(AppTokens.space24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(timeLabel, style: textTheme.displayLarge),
                ),
                const SizedBox(height: AppTokens.space4),
                Text(subLabel, style: textTheme.bodySmall),
              ],
            ),
          ),
        ],
      ),
    );
  }
}