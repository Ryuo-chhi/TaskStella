import 'package:flutter/material.dart';
import 'package:task_stella/model/priority.dart';
import 'package:task_stella/model/task.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';
import 'package:task_stella/ui/widgets/date_format_helper.dart';
import 'package:task_stella/ui/widgets/priority_pill.dart';

/// Soft tinted card displaying a single [Task] with checkbox, priority, and due date.
class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onToggle,
    required this.onTap,
    this.onDelete,
  });

  final Task task;
  final VoidCallback onToggle;
  final VoidCallback onTap;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final isDone = task.isCompleted;
    final dueText = task.dueDate == null
        ? 'No due date'
        : formatDateAndTime(task.dueDate!);

    // Completed tasks always use Sage tint; open tasks follow priority tint.
    final cardColor = isDone
        ? colors.tintSage
        : switch (task.priority) {
            Priority.high => colors.tintPeach,
            Priority.medium => colors.tintLavender,
            Priority.low => colors.tintSage,
          };

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space8,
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
                      decoration: isDone ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: AppTokens.space8),
                  Wrap(
                    spacing: AppTokens.space8,
                    runSpacing: AppTokens.space4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      // White pill stands out clearly on top of tinted task cards.
                      PriorityPill(priority: task.priority),
                      Text(dueText, style: textTheme.bodySmall),
                    ],
                  ),
                ],
              ),
            ),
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
