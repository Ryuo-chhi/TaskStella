import 'package:flutter/material.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';
import 'package:task_stella/ui/widgets/confirm_dialog.dart';

/// Shared modal bottom sheet frame for create/edit forms.
///
/// Handles the drag handle pill, close (`X`) button, centered title, optional
/// trailing action, keyboard inset padding, and `"Discard changes?"` guard on
/// close, swipe-down, scrim tap, or back press.
class FormBottomSheet extends StatefulWidget {
  const FormBottomSheet({
    super.key,
    required this.title,
    required this.child,
    this.trailing,
    this.hasUnsavedChanges = false,
    this.discardMessage = 'Your unsaved changes will be lost.',
  });

  final String title;
  final Widget child;
  final Widget? trailing;
  final bool hasUnsavedChanges;
  final String discardMessage;

  /// Presents a form sheet with consistent TaskStella styling and drag guard.
  static Future<T?> show<T>(
    BuildContext context, {
    required WidgetBuilder builder,
  }) {
    final colors = AppColors.of(context);
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      // Custom drag handling in FormBottomSheet intercepts unsaved edits.
      enableDrag: false,
      backgroundColor: colors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTokens.radiusSheet),
        ),
      ),
      builder: builder,
    );
  }

  @override
  State<FormBottomSheet> createState() => _FormBottomSheetState();
}

class _FormBottomSheetState extends State<FormBottomSheet> {
  static const double _dismissSwipeVelocity = 300.0;

  double _verticalDragDistance = 0;
  bool _isConfirmingDiscard = false;

  Future<void> _confirmDiscard() async {
    if (_isConfirmingDiscard) {
      return;
    }
    _isConfirmingDiscard = true;
    try {
      final shouldDiscard = await ConfirmDialog.show(
        context,
        title: 'Discard changes?',
        message: widget.discardMessage,
        confirmLabel: 'Discard',
        cancelLabel: 'Keep editing',
      );
      if (shouldDiscard == true && mounted) {
        Navigator.of(context).pop();
      }
    } finally {
      _isConfirmingDiscard = false;
    }
  }

  Future<void> _handleClose() async {
    if (!widget.hasUnsavedChanges) {
      Navigator.of(context).pop();
      return;
    }
    await _confirmDiscard();
  }

  void _handleVerticalDragStart(DragStartDetails details) {
    _verticalDragDistance = 0;
  }

  void _handleVerticalDragUpdate(DragUpdateDetails details) {
    _verticalDragDistance += details.delta.dy;
  }

  void _handleVerticalDragEnd(DragEndDetails details) {
    final velocity = details.primaryVelocity ?? 0;
    if (_verticalDragDistance > AppTokens.minTouchTarget ||
        velocity > _dismissSwipeVelocity) {
      _handleClose();
    }
    _verticalDragDistance = 0;
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return PopScope(
      canPop: !widget.hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          _confirmDiscard();
        }
      },
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onVerticalDragStart: _handleVerticalDragStart,
        onVerticalDragUpdate: _handleVerticalDragUpdate,
        onVerticalDragEnd: _handleVerticalDragEnd,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(context).bottom,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: AppTokens.space12),
                Container(
                  width: AppTokens.space32 + AppTokens.space8,
                  height: AppTokens.space4,
                  decoration: BoxDecoration(
                    color: colors.divider,
                    borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.space12,
                    vertical: AppTokens.space8,
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: _handleClose,
                        tooltip: 'Close',
                        color: colors.textSecondary,
                        icon: const Icon(Icons.close),
                      ),
                      Expanded(
                        child: Text(
                          widget.title,
                          textAlign: TextAlign.center,
                          style: textTheme.titleMedium,
                        ),
                      ),
                      widget.trailing ??
                          const SizedBox(
                            width: AppTokens.minTouchTarget,
                            height: AppTokens.minTouchTarget,
                          ),
                    ],
                  ),
                ),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(
                      AppTokens.screenPadding,
                      AppTokens.space8,
                      AppTokens.screenPadding,
                      AppTokens.screenPadding,
                    ),
                    child: widget.child,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
