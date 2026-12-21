import 'package:flutter/material.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';

/// Displays a Star Coin balance or reward badge.
///
/// Temporary drop-in placeholder matching Member B's `CoinChip` contract
/// (`docs/milestone-3.md` §2.2) and styled to match the FigCraft `"Zin"`
/// design (`04 Home`). Replace with Member B's implementation once merged.
class CoinChip extends StatelessWidget {
  const CoinChip({super.key, required this.amount, this.showPlusSign = false});

  final int amount;
  final bool showPlusSign;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final label = showPlusSign && amount > 0 ? '+$amount' : '$amount';

    return Container(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.space8,
        AppTokens.space4,
        AppTokens.space12,
        AppTokens.space4,
      ),
      decoration: BoxDecoration(
        color: colors.tintButter,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // colors.reward is fill only — never used as text color.
          Container(
            width: AppTokens.space24,
            height: AppTokens.space24,
            decoration: BoxDecoration(
              color: colors.reward,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.star_outline_rounded,
              size: AppTokens.space16,
              color: colors.onReward,
            ),
          ),
          const SizedBox(width: AppTokens.space8),
          Text(
            label,
            style: textTheme.labelMedium?.copyWith(
              color: colors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
