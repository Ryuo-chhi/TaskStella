import 'package:flutter/material.dart';
import 'package:task_stella/ui/theme/app_colors.dart';

/// Round primary floating "+" button used on task and assignment lists.
class FloatingAddButton extends StatelessWidget {
  const FloatingAddButton({
    super.key,
    required this.onPressed,
    this.tooltip = 'Add',
  });

  final VoidCallback onPressed;
  final String tooltip;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    return FloatingActionButton(
      onPressed: onPressed,
      tooltip: tooltip,
      backgroundColor: colors.primary,
      foregroundColor: colors.onPrimary,
      elevation: 0,
      shape: const CircleBorder(),
      child: const Icon(Icons.add),
    );
  }
}
