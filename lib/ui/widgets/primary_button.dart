import 'package:flutter/material.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';

/// Primary action button (Deep Sage pill).
///
/// Full-width and 56 dp tall by default; pass [isFullWidth] = `false` and/or
/// [isCompact] = `true` for a content-sized, 48 dp tall variant.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isEnabled = true,
    this.isFullWidth = true,
    this.isCompact = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isEnabled;
  final bool isFullWidth;
  final bool isCompact;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return ElevatedButton(
      onPressed: isEnabled ? onPressed : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        disabledBackgroundColor: colors.disabledFill,
        disabledForegroundColor: colors.disabledContent,
        elevation: 0,
        minimumSize: Size(
          isFullWidth ? double.infinity : 0,
          isCompact
              ? AppTokens.minTouchTarget
              : AppTokens.space32 + AppTokens.space24,
        ),
        tapTargetSize: isCompact ? MaterialTapTargetSize.shrinkWrap : null,
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.space24),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        ),
        textStyle: textTheme.labelLarge,
      ),
      child: Text(label),
    );
  }
}
