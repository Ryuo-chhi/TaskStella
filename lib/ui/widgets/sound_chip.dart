import 'package:flutter/material.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';
import 'package:task_stella/ui/widgets/coin_chip.dart';

class SoundChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final bool isLocked;
  final int? price;
  final IconData icon;
  final VoidCallback onTap;

  const SoundChip({
    super.key,
    required this.label,
    required this.isSelected,
    this.isLocked = false,
    this.price,
    this.icon = Icons.water_drop_outlined,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    final backgroundColor = isSelected ? colors.accent : colors.surface;
    final foregroundColor = isSelected
        ? colors.onAccent
        : (isLocked ? colors.textSecondary : colors.textPrimary);

    return Material(
      color: backgroundColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        side: BorderSide(color: isSelected ? colors.accent : colors.divider),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppTokens.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.space16,
              vertical: AppTokens.space8,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: AppTokens.space18, color: foregroundColor),
                const SizedBox(width: AppTokens.space8),
                Text(
                  label,
                  style: textTheme.bodyMedium?.copyWith(
                    color: foregroundColor,
                    fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
                if (isLocked) ...[
                  const SizedBox(width: AppTokens.space8),
                  Icon(
                    Icons.lock_outline_rounded,
                    size: AppTokens.space16,
                    color: colors.textSecondary,
                  ),
                  if (price != null && price! > 0) ...[
                    const SizedBox(width: AppTokens.space4),
                    CoinChip(amount: price!, compact: true)
                  ]
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
