import 'package:flutter/material.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';

/// Displays a Star Coin balance or reward badge.
///
/// Uses [AppColors.reward] strictly as the star icon fill (never text color)
/// so text contrast stays readable across all themes.
class CoinChip extends StatelessWidget {
  final int amount;
  final bool showPlusSign;
  final bool compact;

  const CoinChip({
    super.key,
    required this.amount,
    this.showPlusSign = false,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final prefix = showPlusSign && amount > 0 ? '+' : '';
    final label = '$prefix$amount';

    final horizontalPadding = compact ? AppTokens.space8 : AppTokens.space12;
    final verticalPadding = compact ? AppTokens.space4 : AppTokens.space8;
    final iconSize = compact ? AppTokens.space16 : AppTokens.space18;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: horizontalPadding,
        vertical: verticalPadding,
      ),
      decoration: BoxDecoration(
        color: colors.tintButter,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: iconSize,
            height: iconSize,
            decoration: BoxDecoration(
              color: colors.reward,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.star_rounded,
              size: iconSize - AppTokens.space4,
              color: colors.onReward,
            ),
          ),
          const SizedBox(width: AppTokens.space4),
          Text(
            label,
            style: (compact ? textTheme.labelSmall : textTheme.labelMedium)
                ?.copyWith(color: colors.textPrimary),
          ),
        ],
      ),
    );
  }
}
