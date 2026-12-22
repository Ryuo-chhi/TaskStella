import 'package:flutter/material.dart';
import 'package:task_stella/model/assignment_status.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';

/// Color styles supported by [StatusChip].
enum StatusChipVariant {
  neutral,
  upcoming,
  inProgress,
  overdue,
  completed,
  active,
  paused,
}

/// Displays a status badge using both an icon and a text label.
class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    required this.icon,
    this.variant = StatusChipVariant.neutral,
  });

  /// Helper constructor mapping an [AssignmentStatus] to its label, icon, and color.
  factory StatusChip.fromAssignmentStatus(AssignmentStatus status) {
    return switch (status) {
      AssignmentStatus.upcoming => const StatusChip(
        label: 'Upcoming',
        icon: Icons.schedule_rounded,
        variant: StatusChipVariant.upcoming,
      ),
      AssignmentStatus.inProgress => const StatusChip(
        label: 'In Progress',
        icon: Icons.timelapse_rounded,
        variant: StatusChipVariant.inProgress,
      ),
      AssignmentStatus.overdue => const StatusChip(
        label: 'Overdue',
        icon: Icons.error_outline_rounded,
        variant: StatusChipVariant.overdue,
      ),
      AssignmentStatus.completed => const StatusChip(
        label: 'Completed',
        icon: Icons.check_circle_outline_rounded,
        variant: StatusChipVariant.completed,
      ),
    };
  }

  final String label;
  final IconData icon;
  final StatusChipVariant variant;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    final (Color textColor, Color fillColor) = switch (variant) {
      StatusChipVariant.neutral => (colors.textSecondary, colors.divider),
      StatusChipVariant.upcoming => (colors.accentOnTint, colors.tintLavender),
      StatusChipVariant.inProgress => (colors.warning, colors.tintButter),
      StatusChipVariant.overdue => (colors.alert, colors.tintPeach),
      StatusChipVariant.completed => (colors.primary, colors.tintSage),
      StatusChipVariant.active => (colors.primary, colors.tintSage),
      StatusChipVariant.paused => (colors.warning, colors.tintButter),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.space8,
        vertical: AppTokens.space4,
      ),
      decoration: BoxDecoration(
        color: fillColor,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: AppTokens.space16, color: textColor),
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
