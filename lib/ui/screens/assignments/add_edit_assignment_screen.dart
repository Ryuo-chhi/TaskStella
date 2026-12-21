import 'package:flutter/material.dart';
import 'package:task_stella/model/assignment.dart';
import 'package:task_stella/model/priority.dart';
import 'package:task_stella/service/assignment_service.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';
import 'package:task_stella/ui/widgets/app_text_field.dart';
import 'package:task_stella/ui/widgets/chip_selector.dart';
import 'package:task_stella/ui/widgets/confirm_dialog.dart';
import 'package:task_stella/ui/widgets/date_picker_row.dart';
import 'package:task_stella/ui/widgets/delete_overflow_menu.dart';
import 'package:task_stella/ui/widgets/form_bottom_sheet.dart';
import 'package:task_stella/ui/widgets/primary_button.dart';

/// Result returned when [AddEditAssignmentScreen] closes.
///
/// Gives the caller whether data changed and, on delete, the removed snapshot
/// and index needed to offer Undo.
class AddEditAssignmentResult {
  const AddEditAssignmentResult.saved()
    : didChange = true,
      deletedAssignment = null,
      deletedIndex = null;

  const AddEditAssignmentResult.deleted(Assignment assignment, {int? index})
    : didChange = true,
      deletedAssignment = assignment,
      deletedIndex = index;

  final bool didChange;
  final Assignment? deletedAssignment;
  final int? deletedIndex;
}

/// Modal bottom sheet form for creating or editing an [Assignment].
class AddEditAssignmentScreen extends StatefulWidget {
  const AddEditAssignmentScreen({
    super.key,
    required this.assignmentService,
    this.existingAssignment,
  });

  final AssignmentService assignmentService;
  final Assignment? existingAssignment;

  @override
  State<AddEditAssignmentScreen> createState() =>
      _AddEditAssignmentScreenState();
}

class _AddEditAssignmentScreenState extends State<AddEditAssignmentScreen> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  // Initial snapshot used to detect unsaved edits.
  late final String _initialTitle;
  late final DateTime? _initialDueDate;
  late final Priority _initialPriority;
  late final String _initialDescription;

  DateTime? _selectedDueDate;
  late Priority _selectedPriority;
  String? _titleError;
  String? _dueDateError;

  bool get _isEditMode => widget.existingAssignment != null;

  bool get _hasChanges =>
      _titleController.text != _initialTitle ||
      _selectedDueDate != _initialDueDate ||
      _selectedPriority != _initialPriority ||
      _descriptionController.text != _initialDescription;

  @override
  void initState() {
    super.initState();
    final existing = widget.existingAssignment;
    _initialTitle = existing?.title ?? '';
    _initialDueDate = existing?.dueDate;
    _initialPriority = existing?.priority ?? Priority.medium;
    _initialDescription = existing?.description ?? '';

    _titleController = TextEditingController(text: _initialTitle);
    _descriptionController = TextEditingController(text: _initialDescription);
    _selectedDueDate = _initialDueDate;
    _selectedPriority = _initialPriority;

    _titleController.addListener(_handleFormChanged);
    _descriptionController.addListener(_handleFormChanged);
  }

  @override
  void dispose() {
    _titleController.removeListener(_handleFormChanged);
    _descriptionController.removeListener(_handleFormChanged);
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  void _handleFormChanged() {
    setState(() {
      if (_titleError != null && _titleController.text.trim().isNotEmpty) {
        _titleError = null;
      }
    });
  }

  void _handleSave() {
    final trimmedTitle = _titleController.text.trim();
    final trimmedDescription = _descriptionController.text.trim();

    final titleError = trimmedTitle.isEmpty ? 'Title cannot be empty' : null;
    final dueDateError = _selectedDueDate == null
        ? 'Please select a due date'
        : null;

    if (titleError != null || dueDateError != null) {
      setState(() {
        _titleError = titleError;
        _dueDateError = dueDateError;
      });
      return;
    }

    try {
      final description = trimmedDescription.isEmpty
          ? null
          : trimmedDescription;
      if (_isEditMode) {
        // updateAssignment keeps existing subtasks intact automatically.
        widget.assignmentService.updateAssignment(
          widget.existingAssignment!.id,
          title: trimmedTitle,
          dueDate: _selectedDueDate,
          priority: _selectedPriority,
          description: description,
          clearDescription: trimmedDescription.isEmpty,
        );
      } else {
        widget.assignmentService.createAssignment(
          trimmedTitle,
          _selectedDueDate!,
          priority: _selectedPriority,
          description: description,
        );
      }
      Navigator.of(context).pop(const AddEditAssignmentResult.saved());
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
    final assignment = widget.existingAssignment;
    if (assignment == null) {
      return;
    }

    final assignments = widget.assignmentService.assignments;
    final deletedIndex = assignments.indexWhere((a) => a.id == assignment.id);
    final deletedSnapshot = deletedIndex >= 0
        ? assignments[deletedIndex]
        : assignment;

    final confirmed = await ConfirmDialog.show(
      context,
      title: 'Delete this assignment?',
      message: 'Delete "${assignment.title}" and all child subtasks?',
      confirmLabel: 'Delete',
      cancelLabel: 'Cancel',
    );
    if (confirmed == true && mounted) {
      try {
        widget.assignmentService.deleteAssignment(assignment.id);
      } on ArgumentError {
        // Already removed; still close cleanly.
      }
      Navigator.of(context).pop(
        AddEditAssignmentResult.deleted(
          deletedSnapshot,
          index: deletedIndex >= 0 ? deletedIndex : null,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return FormBottomSheet(
      title: _isEditMode ? 'Edit assignment' : 'New assignment',
      hasUnsavedChanges: _hasChanges,
      trailing: _isEditMode
          ? DeleteOverflowMenu(
              label: 'Delete assignment',
              onDelete: _handleDelete,
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Title',
            controller: _titleController,
            hintText: 'What is the assignment?',
            errorText: _titleError,
          ),
          const SizedBox(height: AppTokens.space24),
          DatePickerRow(
            label: 'Due date',
            selectedDate: _selectedDueDate,
            isOptional: false,
            includeTime: true,
            errorText: _dueDateError,
            onDateChanged: (date) {
              setState(() {
                _selectedDueDate = date;
                _dueDateError = null;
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
            colorBuilder: (priority, colors) => switch (priority) {
              Priority.low => colors.primary,
              Priority.medium => colors.warning,
              Priority.high => colors.alert,
            },
            selectedFillBuilder: (priority, colors) => switch (priority) {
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
          const SizedBox(height: AppTokens.space24),
          AppTextField(
            label: 'Description (optional)',
            controller: _descriptionController,
            hintText: 'Notes or instructions...',
            maxLines: 3,
          ),
          const SizedBox(height: AppTokens.sectionGap),
          PrimaryButton(
            label: _isEditMode ? 'Save changes' : 'Save assignment',
            isEnabled: _hasChanges,
            onPressed: _handleSave,
          ),
        ],
      ),
    );
  }
}
