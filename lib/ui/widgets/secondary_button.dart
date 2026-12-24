import 'package:flutter/material.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';

/// Full-width secondary action button (Sage Tint or White pill, 56 dp tall).
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isEnabled = true,
    this.isWhite = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isEnabled;
  final bool isWhite;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return ElevatedButton(
      onPressed: isEnabled ? onPressed : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: isWhite ? colors.surface : colors.tintSage,
        foregroundColor: colors.primary,
        disabledBackgroundColor: colors.disabledFill,
        disabledForegroundColor: colors.disabledContent,
        elevation: 0,
        minimumSize: const Size(
          double.infinity,
          AppTokens.space32 + AppTokens.space24,
        ),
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
