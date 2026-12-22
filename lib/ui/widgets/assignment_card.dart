import 'package:flutter/material.dart';
import 'package:task_stella/model/assignment.dart';
import 'package:task_stella/model/assignment_status.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';
import 'package:task_stella/ui/widgets/date_format_helper.dart';
import 'package:task_stella/ui/widgets/priority_pill.dart';
import 'package:task_stella/ui/widgets/progress_bar.dart';
import 'package:task_stella/ui/widgets/status_chip.dart';

/// Borderless white card displaying an [Assignment] summary and subtask progress.
class AssignmentCard extends StatelessWidget {
  const AssignmentCard({
    super.key,
    required this.assignment,
    required this.status,
    required this.onTap,
  });

  final Assignment assignment;
  final AssignmentStatus status;
  final VoidCallback onTap;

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

    return GestureDetector(
      onTap: onTap,
      child: Container(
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
                  child: Text(
                    assignment.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall,
                  ),
                ),
                const SizedBox(width: AppTokens.space8),
                StatusChip.fromAssignmentStatus(status),
              ],
            ),
            const SizedBox(height: AppTokens.space8),
            Wrap(
              spacing: AppTokens.space8,
              runSpacing: AppTokens.space4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                // Tinted pill reads clearly against the white assignment card.
                PriorityPill(priority: assignment.priority, tinted: true),
                Text(
                  'Due ${formatShortDate(assignment.dueDate)}',
                  style: textTheme.bodySmall?.copyWith(
                    color: isOverdue ? colors.alert : colors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppTokens.space12),
            ProgressBar(ratio: assignment.progressRatio, label: progressLabel),
          ],
        ),
      ),
    );
  }
}
