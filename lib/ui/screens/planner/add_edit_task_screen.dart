import 'package:flutter/material.dart';
import 'package:task_stella/model/priority.dart';
import 'package:task_stella/model/task.dart';
import 'package:task_stella/service/task_service.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';
import 'package:task_stella/ui/widgets/app_text_field.dart';
import 'package:task_stella/ui/widgets/chip_selector.dart';
import 'package:task_stella/ui/widgets/confirm_dialog.dart';
import 'package:task_stella/ui/widgets/date_picker_row.dart';
import 'package:task_stella/ui/widgets/primary_button.dart';

/// Result returned when [AddEditTaskScreen] closes.
class AddEditTaskResult {
  const AddEditTaskResult.saved()
    : didChange = true,
      deletedTask = null,
      deletedIndex = null;

  const AddEditTaskResult.deleted(Task task, {int? index})
    : didChange = true,
      deletedTask = task,
      deletedIndex = index;

  final bool didChange;
  final Task? deletedTask;
  final int? deletedIndex;
}

enum _TaskMenuAction { delete }

/// Form for creating a new [Task] or editing an existing one.
///
/// Presented as a modal bottom sheet, styled to match the FigCraft `"Screens"`
/// frames (`06 Add Task`, `06 Add Task / Error`, `06 Edit Task`).
class AddEditTaskScreen extends StatefulWidget {
  const AddEditTaskScreen({
    super.key,
    required this.taskService,
    this.existingTask,
  });

  final TaskService taskService;
  final Task? existingTask;

  @override
  State<AddEditTaskScreen> createState() => _AddEditTaskScreenState();
}

class _AddEditTaskScreenState extends State<AddEditTaskScreen> {
  static const double _dismissSwipeVelocity = 300.0;

  late final TextEditingController _titleController;
  late final String _initialTitle;
  late final Priority _initialPriority;
  late final DateTime? _initialDueDate;
  late Priority _selectedPriority;
  DateTime? _selectedDueDate;
  String? _titleError;
  double _verticalDragDistance = 0;
  bool _isConfirmingDiscard = false;

  bool get _isEditMode => widget.existingTask != null;

  bool get _hasChanges =>
      _titleController.text != _initialTitle ||
      _selectedPriority != _initialPriority ||
      _selectedDueDate != _initialDueDate;

  @override
  void initState() {
    super.initState();
    _initialTitle = widget.existingTask?.title ?? '';
    _initialPriority = widget.existingTask?.priority ?? Priority.medium;
    _initialDueDate = widget.existingTask?.dueDate;
    _titleController = TextEditingController(text: _initialTitle);
    _selectedPriority = _initialPriority;
    _selectedDueDate = _initialDueDate;
    _titleController.addListener(_handleTitleChanged);
  }

  @override
  void dispose() {
    _titleController.removeListener(_handleTitleChanged);
    _titleController.dispose();
    super.dispose();
  }

  void _handleTitleChanged() {
    setState(() {
      if (_titleError != null && _titleController.text.trim().isNotEmpty) {
        _titleError = null;
      }
    });
  }

  Future<void> _confirmDiscard() async {
    if (_isConfirmingDiscard) {
      return;
    }
    _isConfirmingDiscard = true;
    try {
      final shouldDiscard = await ConfirmDialog.show(
        context,
        title: 'Discard changes?',
        message: 'Your unsaved changes will be lost.',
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
    if (!_hasChanges) {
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

  void _handleSave() {
    try {
      if (_isEditMode) {
        widget.taskService.updateTask(
          widget.existingTask!.id,
          title: _titleController.text,
          priority: _selectedPriority,
          dueDate: _selectedDueDate,
          clearDueDate: _selectedDueDate == null,
        );
      } else {
        widget.taskService.createTask(
          _titleController.text,
          priority: _selectedPriority,
          dueDate: _selectedDueDate,
        );
      }
      Navigator.of(context).pop(const AddEditTaskResult.saved());
    } on ArgumentError catch (e) {
      final message = e.message;
      setState(() {
        _titleError = message is String && message.isNotEmpty
            ? message
            : 'Title cannot be empty';
      });
    }
  }

  Future<void> _handleDelete() async {
    final task = widget.existingTask;
    if (task == null) {
      return;
    }
    final tasks = widget.taskService.tasks;
    final deletedIndex = tasks.indexWhere((t) => t.id == task.id);
    final deletedSnapshot = deletedIndex >= 0 ? tasks[deletedIndex] : task;

    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Delete this task?',
      message: 'Are you sure you want to delete "${task.title}"?',
      confirmLabel: 'Delete',
      cancelLabel: 'Cancel',
    );
    if (confirmed == true && mounted) {
      try {
        widget.taskService.deleteTask(task.id);
      } on ArgumentError {
        // Task was already removed; just return to the list.
      }
      Navigator.of(context).pop(
        AddEditTaskResult.deleted(
          deletedSnapshot,
          index: deletedIndex >= 0 ? deletedIndex : null,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return PopScope(
      canPop: !_hasChanges,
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
                          _isEditMode ? 'Edit task' : 'New task',
                          textAlign: TextAlign.center,
                          style: textTheme.titleMedium,
                        ),
                      ),
                      if (_isEditMode)
                        PopupMenuButton<_TaskMenuAction>(
                          tooltip: 'More options',
                          icon: Icon(
                            Icons.more_horiz,
                            color: colors.textSecondary,
                          ),
                          color: colors.surface,
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppTokens.radiusInput,
                            ),
                          ),
                          onSelected: (action) {
                            if (action == _TaskMenuAction.delete) {
                              _handleDelete();
                            }
                          },
                          itemBuilder: (context) => [
                            PopupMenuItem<_TaskMenuAction>(
                              value: _TaskMenuAction.delete,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.delete_outline,
                                    color: colors.alert,
                                    size: AppTokens.space24,
                                  ),
                                  const SizedBox(width: AppTokens.space12),
                                  Text(
                                    'Delete task',
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: colors.alert,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      else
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
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppTextField(
                          label: 'Title',
                          controller: _titleController,
                          hintText: 'What do you need to do?',
                          errorText: _titleError,
                        ),
                        const SizedBox(height: AppTokens.space24),
                        DatePickerRow(
                          label: 'Due date',
                          selectedDate: _selectedDueDate,
                          isOptional: true,
                          includeTime: true,
                          onDateChanged: (date) {
                            setState(() {
                              _selectedDueDate = date;
                            });
                          },
                        ),
                        const SizedBox(height: AppTokens.space24),
                        ChipSelector<Priority>(
                          label: 'Priority',
                          options: Priority.values,
                          selectedOption: _selectedPriority,
                          labelBuilder: (priority) => switch (priority) {
                            Priority.low => 'Low',
                            Priority.medium => 'Medium',
                            Priority.high => 'High',
                          },
                          iconBuilder: (_) => Icons.flag_outlined,
                          colorBuilder: (priority, colors) =>
                              switch (priority) {
                                Priority.low => colors.primary,
                                Priority.medium => colors.warning,
                                Priority.high => colors.alert,
                              },
                          selectedFillBuilder: (priority, colors) =>
                              switch (priority) {
                                Priority.low => colors.tintSage,
                                Priority.medium => colors.tintButter,
                                Priority.high => colors.tintPeach,
                              },
                          onSelected: (priority) {
                            setState(() {
                              _selectedPriority = priority;
                            });
                          },
                        ),
                        const SizedBox(height: AppTokens.sectionGap),
                        PrimaryButton(
                          label: _isEditMode ? 'Save changes' : 'Save task',
                          isEnabled: _hasChanges,
                          onPressed: _handleSave,
                        ),
                      ],
                    ),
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
