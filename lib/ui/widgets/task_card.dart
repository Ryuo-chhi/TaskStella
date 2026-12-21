import 'package:flutter/material.dart';
import 'package:task_stella/model/task.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';
import 'package:task_stella/ui/widgets/date_format_helper.dart';
import 'package:task_stella/ui/widgets/priority_pill.dart';

/// Card displaying a single [Task] with circular checkbox, relative due label,
/// and priority pill (matching the FigCraft `"Zin"` design).
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onTap,
    this.onDelete,
    this.now,
  });

  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onTap;
  final VoidCallback? onDelete;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final referenceNow = now ?? DateTime.now();
    final isDone = task.isCompleted;
    final isOverdue = !isDone && task.isOverdue(referenceNow);

    // Surface color matches FigCraft "Zin": Sage when done, Peach when overdue,
    // clean white surface for active tasks.
    final cardColor = isDone
        ? colors.tintSage
        : (isOverdue ? colors.tintPeach : colors.surface);

    final subtitleText = isDone && task.completedAt != null
        ? formatCompletedDate(task.completedAt!, now: referenceNow)
        : (task.dueDate == null
              ? 'No due date'
              : formatRelativeTaskDue(
                  task.dueDate!,
                  now: referenceNow,
                  isCompleted: isDone,
                ));

    final subtitleColor = isOverdue ? colors.alert : colors.textSecondary;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space12,
          vertical: AppTokens.space12,
        ),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        ),
        child: Row(
          children: [
            Checkbox(
              value: isDone,
              onChanged: (_) => onToggle(),
              activeColor: colors.primary,
              checkColor: colors.onPrimary,
              shape: const CircleBorder(),
              side: BorderSide(color: colors.textSecondary, width: 1.5),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall?.copyWith(
                      color: isDone ? colors.textSecondary : colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: AppTokens.space4),
                  Row(
                    children: [
                      Icon(
                        isOverdue ? Icons.error_outline : Icons.access_time,
                        size: AppTokens.space16,
                        color: subtitleColor,
                      ),
                      const SizedBox(width: AppTokens.space4),
                      Expanded(
                        child: Text(
                          subtitleText,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodySmall?.copyWith(
                            color: subtitleColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (!isDone) ...[
              const SizedBox(width: AppTokens.space8),
              // Tinted pill on white card; crisp white pill on peach overdue card.
              PriorityPill(priority: task.priority, tinted: !isOverdue),
            ],
            if (onDelete != null)
              IconButton(
                onPressed: onDelete,
                tooltip: 'Delete task',
                color: colors.alert,
                icon: const Icon(Icons.delete_outline),
              ),
          ],
        ),
      ),
    );
  }
}
