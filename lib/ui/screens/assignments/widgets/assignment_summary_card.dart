import 'package:flutter/material.dart';
import 'package:task_stella/model/assignment.dart';
import 'package:task_stella/model/assignment_status.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';
import 'package:task_stella/ui/widgets/date_format_helper.dart';
import 'package:task_stella/ui/widgets/priority_pill.dart';
import 'package:task_stella/ui/widgets/progress_bar.dart';
import 'package:task_stella/ui/widgets/status_chip.dart';

/// Top summary card showing an [Assignment]'s status, priority, due date,
/// optional description, and subtask progress.
class AssignmentSummaryCard extends StatelessWidget {
  const AssignmentSummaryCard({
    super.key,
    required this.assignment,
    required this.status,
  });

  final Assignment assignment;
  final AssignmentStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final totalSubtasks = assignment.subtasks.length;
    final completedSubtasks = assignment.subtasks
        .where((s) => s.isCompleted)
        .length;
    final progressLabel = totalSubtasks == 0
        ? 'No subtasks yet'
        : '$completedSubtasks/$totalSubtasks subtasks';
    final isOverdue = status == AssignmentStatus.overdue;
    final description = assignment.description?.trim();

    return Container(
      padding: const EdgeInsets.all(AppTokens.cardPadding),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(assignment.title, style: textTheme.titleMedium),
              ),
              const SizedBox(width: AppTokens.space8),
              StatusChip.fromAssignmentStatus(status),
            ],
          ),
          const SizedBox(height: AppTokens.space12),
          Wrap(
            spacing: AppTokens.space8,
            runSpacing: AppTokens.space8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              PriorityPill(priority: assignment.priority, tinted: true),
              Text(
                'Due ${formatDateAndTime(assignment.dueDate)}',
                style: textTheme.bodySmall?.copyWith(
                  color: isOverdue ? colors.alert : colors.textSecondary,
                ),
              ),
            ],
          ),
          if (description != null && description.isNotEmpty) ...[
            const SizedBox(height: AppTokens.space12),
            Text(
              description,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: AppTokens.space16),
          ProgressBar(ratio: assignment.progressRatio, label: progressLabel),
        ],
      ),
    );
  }
}

/// Compact sage callout shown above the bottom complete button when all
/// subtasks are done and the assignment is still open.
class AllSubtasksDoneBanner extends StatelessWidget {
  const AllSubtasksDoneBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.space16,
        vertical: AppTokens.space12,
      ),
      decoration: BoxDecoration(
        color: colors.tintSage,
        borderRadius: BorderRadius.circular(AppTokens.radiusInput),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.check_circle_outline_rounded,
            color: colors.primary,
            size: AppTokens.space24,
          ),
          const SizedBox(width: AppTokens.space12),
          Expanded(
            child: Text(
              'All subtasks done! Ready to wrap up this assignment?',
              style: textTheme.bodyMedium?.copyWith(
                color: colors.textPrimary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact badge shown once an assignment has been marked completed.
class AssignmentCompletedBanner extends StatelessWidget {
  const AssignmentCompletedBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.space16,
        vertical: AppTokens.space12,
      ),
      decoration: BoxDecoration(
        color: colors.tintSage,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.check_circle_rounded,
            color: colors.primary,
            size: AppTokens.space24,
          ),
          const SizedBox(width: AppTokens.space8),
          Text(
            'Assignment completed',
            style: textTheme.titleSmall?.copyWith(color: colors.primary),
          ),
        ],
      ),
    );
  }
}
