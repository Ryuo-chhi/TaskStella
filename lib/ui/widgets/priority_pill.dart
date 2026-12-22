import 'package:flutter/material.dart';
import 'package:task_stella/model/priority.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';

/// Displays a priority badge with a flag icon and text label (never color alone).
///
/// Uses a crisp white fill by default so it reads well on tinted task cards.
/// Pass `tinted: true` when placing it on a white card or background.
class PriorityPill extends StatelessWidget {
  const PriorityPill({super.key, required this.priority, this.tinted = false});

  final Priority priority;
  final bool tinted;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    final (String label, Color textColor, Color tintFill) = switch (priority) {
      Priority.low => ('Low', colors.primary, colors.tintSage),
      Priority.medium => ('Medium', colors.warning, colors.tintButter),
      Priority.high => ('High', colors.alert, colors.tintPeach),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.space8,
        vertical: AppTokens.space4,
      ),
      decoration: BoxDecoration(
        color: tinted ? tintFill : colors.surface,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.flag_outlined, size: AppTokens.space16, color: textColor),
          const SizedBox(width: AppTokens.space4),
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: textColor,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
