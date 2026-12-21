import 'package:flutter/material.dart';
import 'package:task_stella/model/subtask.dart';
import 'package:task_stella/service/assignment_service.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';
import 'package:task_stella/ui/widgets/app_text_field.dart';
import 'package:task_stella/ui/widgets/delete_overflow_menu.dart';
import 'package:task_stella/ui/widgets/form_bottom_sheet.dart';
import 'package:task_stella/ui/widgets/primary_button.dart';

/// Result returned when [AddSubtaskSheet] closes.
class AddSubtaskSheetResult {
  const AddSubtaskSheetResult.saved()
    : didChange = true,
      deletedSubtask = null,
      deletedIndex = null;

  const AddSubtaskSheetResult.deleted(Subtask subtask, {int? index})
    : didChange = true,
      deletedSubtask = subtask,
      deletedIndex = index;

  final bool didChange;
  final Subtask? deletedSubtask;
  final int? deletedIndex;
}

/// Compact modal bottom sheet for adding or editing a [Subtask].
class AddSubtaskSheet extends StatefulWidget {
  const AddSubtaskSheet({
    super.key,
    required this.assignmentService,
    required this.assignmentId,
    this.existingSubtask,
  });

  final AssignmentService assignmentService;
  final String assignmentId;
  final Subtask? existingSubtask;

  @override
  State<AddSubtaskSheet> createState() => _AddSubtaskSheetState();
}

class _AddSubtaskSheetState extends State<AddSubtaskSheet> {
  late final TextEditingController _titleController;
  late final String _initialTitle;
  String? _titleError;

  bool get _isEditMode => widget.existingSubtask != null;

  bool get _hasChanges => _titleController.text != _initialTitle;

  @override
  void initState() {
    super.initState();
    _initialTitle = widget.existingSubtask?.title ?? '';
    _titleController = TextEditingController(text: _initialTitle);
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

  void _handleSave() {
    final trimmed = _titleController.text.trim();
    if (trimmed.isEmpty) {
      setState(() {
        _titleError = 'Title cannot be empty';
      });
      return;
    }

    try {
      if (_isEditMode) {
        widget.assignmentService.updateSubtask(
          widget.assignmentId,
          widget.existingSubtask!.id,
          trimmed,
        );
      } else {
        widget.assignmentService.addSubtask(widget.assignmentId, trimmed);
      }
      Navigator.of(context).pop(const AddSubtaskSheetResult.saved());
    } on ArgumentError catch (e) {
      final message = e.message;
      setState(() {
        _titleError = message is String && message.isNotEmpty
            ? message
            : 'Title cannot be empty';
      });
    }
  }

  void _handleDelete() {
    final subtask = widget.existingSubtask;
    if (subtask == null) {
      return;
    }

    int? deletedIndex;
    Subtask snapshot = subtask;
    for (final assignment in widget.assignmentService.assignments) {
      if (assignment.id == widget.assignmentId) {
        final idx = assignment.subtasks.indexWhere((s) => s.id == subtask.id);
        if (idx >= 0) {
          deletedIndex = idx;
          snapshot = assignment.subtasks[idx];
        }
        break;
      }
    }

    try {
      widget.assignmentService.deleteSubtask(widget.assignmentId, subtask.id);
    } on ArgumentError {
      // Already removed; still close cleanly.
    }
    Navigator.of(context)
        .pop(AddSubtaskSheetResult.deleted(snapshot, index: deletedIndex));
  }

  @override
  Widget build(BuildContext context) {
    return FormBottomSheet(
      title: _isEditMode ? 'Edit subtask' : 'Add subtask',
      hasUnsavedChanges: _hasChanges,
      discardMessage: 'Your unsaved subtask will be lost.',
      trailing: _isEditMode
          ? DeleteOverflowMenu(label: 'Delete subtask', onDelete: _handleDelete)
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Subtask title',
            controller: _titleController,
            hintText: 'What needs to be done?',
            errorText: _titleError,
          ),
          const SizedBox(height: AppTokens.space24),
          PrimaryButton(
            label: _isEditMode ? 'Save changes' : 'Add subtask',
            isEnabled: _hasChanges,
            onPressed: _handleSave,
          ),
        ],
      ),
    );
  }
}
