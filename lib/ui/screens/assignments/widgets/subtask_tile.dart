import 'package:flutter/material.dart';
import 'package:task_stella/model/subtask.dart';
import 'package:task_stella/model/task_status.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';

enum _SubtaskMenuAction { edit, delete }

/// Interactive row that cycles a subtask through `todo -> inProgress -> done`.
///
/// Uses both an icon and a text pill for every state (never color alone), and
/// offers optional edit/delete actions inside a compact trailing menu.
class SubtaskTile extends StatelessWidget {
  const SubtaskTile({
    super.key,
    required this.subtask,
    required this.onTap,
    this.onEdit,
    this.onDelete,
  });

  final Subtask subtask;
  final VoidCallback onTap;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    final (
      IconData icon,
      Color iconColor,
      String label,
      Color? pillFill,
    ) = switch (subtask.status) {
      TaskStatus.todo => (
        Icons.radio_button_unchecked,
        colors.textSecondary,
        'To do',
        null,
      ),
      TaskStatus.inProgress => (
        Icons.timelapse_rounded,
        colors.warning,
        'In progress',
        colors.tintButter,
      ),
      TaskStatus.done => (
        Icons.check_circle_rounded,
        colors.primary,
        'Done',
        colors.tintSage,
      ),
    };

    final isDone = subtask.isCompleted;
    final hasMenu = onEdit != null || onDelete != null;

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(AppTokens.radiusInput),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTokens.radiusInput),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppTokens.minTouchTarget,
          ),
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              AppTokens.space16,
              AppTokens.space12,
              hasMenu ? AppTokens.space4 : AppTokens.space16,
              AppTokens.space12,
            ),
            child: Row(
              children: [
                Icon(icon, color: iconColor, size: AppTokens.space24),
                const SizedBox(width: AppTokens.space12),
                Expanded(
                  child: Text(
                    subtask.title,
                    style: textTheme.bodyMedium?.copyWith(
                      color: isDone ? colors.textSecondary : colors.textPrimary,
                      decoration: isDone ? TextDecoration.lineThrough : null,
                    ),
                  ),
                ),
                const SizedBox(width: AppTokens.space8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.space8,
                    vertical: AppTokens.space4,
                  ),
                  decoration: BoxDecoration(
                    color: pillFill ?? colors.background,
                    borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                  ),
                  child: Text(
                    label,
                    style: textTheme.labelSmall?.copyWith(
                      color: iconColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (hasMenu)
                  PopupMenuButton<_SubtaskMenuAction>(
                    tooltip: 'Subtask options',
                    padding: const EdgeInsets.all(AppTokens.space8),
                    icon: Icon(
                      Icons.more_vert,
                      color: colors.textSecondary,
                      size: AppTokens.space16 + AppTokens.space4,
                    ),
                    color: colors.surface,
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppTokens.radiusInput,
                      ),
                    ),
                    onSelected: (action) {
                      if (action == _SubtaskMenuAction.edit) {
                        onEdit?.call();
                      } else if (action == _SubtaskMenuAction.delete) {
                        onDelete?.call();
                      }
                    },
                    itemBuilder: (context) => [
                      if (onEdit != null)
                        PopupMenuItem<_SubtaskMenuAction>(
                          value: _SubtaskMenuAction.edit,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.edit_outlined,
                                color: colors.textPrimary,
                                size: AppTokens.space16 + AppTokens.space4,
                              ),
                              const SizedBox(width: AppTokens.space12),
                              Flexible(
                                child: Text(
                                  'Edit subtask',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (onDelete != null)
                        PopupMenuItem<_SubtaskMenuAction>(
                          value: _SubtaskMenuAction.delete,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.delete_outline,
                                color: colors.alert,
                                size: AppTokens.space16 + AppTokens.space4,
                              ),
                              const SizedBox(width: AppTokens.space12),
                              Flexible(
                                child: Text(
                                  'Delete subtask',
                                  style: textTheme.bodyMedium?.copyWith(
                                    color: colors.alert,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
