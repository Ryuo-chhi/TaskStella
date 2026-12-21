import 'package:flutter/material.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';

/// Labeled text input matching Figma (radius 20, alert border + icon on error).
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.label,
    required this.controller,
    this.hintText,
    this.errorText,
    this.maxLines = 1,
  });

  final String label;
  final TextEditingController controller;
  final String? hintText;
  final String? errorText;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final hasError = errorText != null;
    final radius = BorderRadius.circular(AppTokens.radiusInput);

    final errorBorder = OutlineInputBorder(
      borderRadius: radius,
      borderSide: BorderSide(color: colors.alert, width: 2),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: textTheme.labelMedium?.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: AppTokens.space8),
        TextField(
          controller: controller,
          maxLines: maxLines,
          style: textTheme.bodyMedium,
          decoration: InputDecoration(
            hintText: hintText,
            enabledBorder: hasError ? errorBorder : null,
            focusedBorder: hasError ? errorBorder : null,
            border: hasError ? errorBorder : null,
          ),
        ),
        if (hasError) ...[
          const SizedBox(height: AppTokens.space8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.error_outline,
                size: AppTokens.space16,
                color: colors.alert,
              ),
              const SizedBox(width: AppTokens.space4),
              Expanded(
                child: Text(
                  errorText!,
                  style: textTheme.bodySmall?.copyWith(color: colors.alert),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
