import 'package:flutter/material.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';

/// Single-select group of borderless pill options (48 dp tall).
///
/// Supports optional leading icons, custom colors, and a trailing check mark
/// when selected (matching Figma `PriorityOption` and `Chip`).
class ChipSelector<T> extends StatelessWidget {
  const ChipSelector({
    super.key,
    required this.options,
    required this.selectedOption,
    required this.labelBuilder,
    required this.onSelected,
    this.label,
    this.iconBuilder,
    this.colorBuilder,
    this.selectedFillBuilder,
  });

  final List<T> options;
  final T selectedOption;
  final String Function(T option) labelBuilder;
  final ValueChanged<T> onSelected;
  final String? label;
  final IconData Function(T option)? iconBuilder;
  final Color Function(T option, AppColors colors)? colorBuilder;
  final Color Function(T option, AppColors colors)? selectedFillBuilder;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null) ...[
          Text(
            label!,
            style: textTheme.labelMedium?.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: AppTokens.space8),
        ],
        Wrap(
          spacing: AppTokens.space8,
          runSpacing: AppTokens.space8,
          children: [
            for (final option in options)
              _buildChip(context, colors, textTheme, option),
          ],
        ),
      ],
    );
  }

  Widget _buildChip(
    BuildContext context,
    AppColors colors,
    TextTheme textTheme,
    T option,
  ) {
    final isSelected = option == selectedOption;
    final accentColor = colorBuilder?.call(option, colors) ?? colors.primary;
    final fillColor = isSelected
        ? (selectedFillBuilder?.call(option, colors) ?? colors.tintSage)
        : colors.surface;
    final textColor = isSelected ? accentColor : colors.textPrimary;
    final icon = iconBuilder?.call(option);

    return GestureDetector(
      onTap: () => onSelected(option),
      child: Container(
        height: AppTokens.minTouchTarget,
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16),
        decoration: BoxDecoration(
          color: fillColor,
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: AppTokens.space16, color: accentColor),
              const SizedBox(width: AppTokens.space8),
            ],
            Text(
              labelBuilder(option),
              style: textTheme.labelMedium?.copyWith(color: textColor),
            ),
            if (isSelected && icon != null) ...[
              const SizedBox(width: AppTokens.space8),
              Icon(
                Icons.check_rounded,
                size: AppTokens.space16,
                color: accentColor,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
