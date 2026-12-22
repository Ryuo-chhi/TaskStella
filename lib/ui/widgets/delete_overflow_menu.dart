import 'package:flutter/material.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';

enum _DeleteMenuAction { delete }

/// Compact `...` overflow menu housing a single destructive Delete action.
///
/// Keeps delete tucked away from primary Save buttons to prevent mis-taps.
class DeleteOverflowMenu extends StatelessWidget {
  const DeleteOverflowMenu({
    super.key,
    required this.label,
    required this.onDelete,
    this.tooltip = 'More options',
  });

  final String label;
  final VoidCallback onDelete;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return PopupMenuButton<_DeleteMenuAction>(
      tooltip: tooltip,
      icon: Icon(Icons.more_horiz, color: colors.textSecondary),
      color: colors.surface,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTokens.radiusInput),
      ),
      onSelected: (action) {
        if (action == _DeleteMenuAction.delete) {
          onDelete();
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem<_DeleteMenuAction>(
          value: _DeleteMenuAction.delete,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.delete_outline,
                color: colors.alert,
                size: AppTokens.space24,
              ),
              const SizedBox(width: AppTokens.space12),
              Flexible(
                child: Text(
                  label,
                  style: textTheme.bodyMedium?.copyWith(color: colors.alert),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
