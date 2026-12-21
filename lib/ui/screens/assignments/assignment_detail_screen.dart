import 'package:flutter/material.dart';
import 'package:task_stella/model/assignment.dart';
import 'package:task_stella/model/subtask.dart';
import 'package:task_stella/service/assignment_service.dart';
import 'package:task_stella/ui/screens/assignments/assignments_screen.dart';
import 'package:task_stella/ui/screens/assignments/widgets/add_subtask_sheet.dart';
import 'package:task_stella/ui/screens/assignments/widgets/assignment_summary_card.dart';
import 'package:task_stella/ui/screens/assignments/widgets/subtask_tile.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';
import 'package:task_stella/ui/widgets/confirm_dialog.dart';
import 'package:task_stella/ui/widgets/delete_overflow_menu.dart';
import 'package:task_stella/ui/widgets/empty_state.dart';
import 'package:task_stella/ui/widgets/form_bottom_sheet.dart';
import 'package:task_stella/ui/widgets/primary_button.dart';
import 'package:task_stella/ui/widgets/section_header.dart';

/// Result returned when [AssignmentDetailScreen] pops back to the list.
class AssignmentDetailResult {
  const AssignmentDetailResult.changed()
    : deletedAssignment = null,
      deletedIndex = null;

  const AssignmentDetailResult.deleted(Assignment assignment, {int? index})
    : deletedAssignment = assignment,
      deletedIndex = index;

  final Assignment? deletedAssignment;
  final int? deletedIndex;
}

/// Full detail view for inspecting an [Assignment] and managing its subtasks.
class AssignmentDetailScreen extends StatefulWidget {
  const AssignmentDetailScreen({
    super.key,
    required this.assignmentService,
    required this.assignmentId,
    this.nowProvider,
  });

  final AssignmentService assignmentService;
  final String assignmentId;
  final DateTime Function()? nowProvider;

  @override
  State<AssignmentDetailScreen> createState() => _AssignmentDetailScreenState();
}

class _AssignmentDetailScreenState extends State<AssignmentDetailScreen> {
  DateTime _now() => (widget.nowProvider ?? DateTime.now)();

  // Always read the latest copy from the service after every mutation.
  Assignment? _currentAssignment() {
    for (final item in widget.assignmentService.assignments) {
      if (item.id == widget.assignmentId) {
        return item;
      }
    }
    return null;
  }

  Future<void> _openEditSheet(Assignment assignment) async {
    final result = await AssignmentsScreen.showAddEditSheet(
      context,
      assignmentService: widget.assignmentService,
      existingAssignment: assignment,
    );
    if (!mounted || result == null) {
      return;
    }
    if (result.deletedAssignment != null) {
      // Forward the deleted assignment so the list screen can show Undo.
      Navigator.of(context).pop(
        AssignmentDetailResult.deleted(
          result.deletedAssignment!,
          index: result.deletedIndex,
        ),
      );
      return;
    }
    if (result.didChange) {
      setState(() {});
    }
  }

  Future<void> _handleDelete(Assignment assignment) async {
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
        // Already removed; still return to the list cleanly.
      }
      Navigator.of(context).pop(
        AssignmentDetailResult.deleted(
          deletedSnapshot,
          index: deletedIndex >= 0 ? deletedIndex : null,
        ),
      );
    }
  }

  void _handleComplete(Assignment assignment) {
    try {
      widget.assignmentService.completeAssignment(assignment.id);
    } on ArgumentError {
      // Assignment no longer exists; rebuild will show the fallback state.
    }
    setState(() {});
  }

  void _handleToggleSubtask(Assignment assignment, Subtask subtask) {
    try {
      widget.assignmentService.toggleSubtask(assignment.id, subtask.id);
    } on ArgumentError {
      // Ignore stale tap if item changed unexpectedly.
    }
    setState(() {});
  }

  void _handleDeleteSubtask(Assignment assignment, Subtask subtask) {
    final deletedIndex = assignment.subtasks.indexWhere(
      (s) => s.id == subtask.id,
    );
    try {
      widget.assignmentService.deleteSubtask(assignment.id, subtask.id);
    } on ArgumentError {
      return;
    }
    setState(() {});
    _showUndoDeleteSubtaskSnackBar(
      assignment.id,
      subtask,
      deletedIndex >= 0 ? deletedIndex : null,
    );
  }

  void _showUndoDeleteSubtaskSnackBar(
    String assignmentId,
    Subtask deleted,
    int? index,
  ) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('Deleted "${deleted.title}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            widget.assignmentService.restoreSubtask(
              assignmentId,
              deleted,
              index: index,
            );
            if (mounted) {
              setState(() {});
            }
          },
        ),
      ),
    );
  }

  Future<void> _openSubtaskSheet(
    Assignment assignment, {
    Subtask? existingSubtask,
  }) async {
    final result = await FormBottomSheet.show<AddSubtaskSheetResult>(
      context,
      builder: (_) => AddSubtaskSheet(
        assignmentService: widget.assignmentService,
        assignmentId: assignment.id,
        existingSubtask: existingSubtask,
      ),
    );
    if (!mounted || result == null || !result.didChange) {
      return;
    }
    setState(() {});
    final deleted = result.deletedSubtask;
    if (deleted != null) {
      _showUndoDeleteSubtaskSnackBar(
        assignment.id,
        deleted,
        result.deletedIndex,
      );
    }
  }

  Widget _buildTopBar(
    AppColors colors,
    TextTheme textTheme,
    Assignment assignment,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTokens.space8,
        vertical: AppTokens.space8,
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () =>
                Navigator.of(context)
                    .pop(const AssignmentDetailResult.changed()),
            tooltip: 'Back',
            color: colors.textPrimary,
            icon: const Icon(Icons.arrow_back),
          ),
          Expanded(
            child: Text(
              'Assignment Detail',
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleMedium,
            ),
          ),
          IconButton(
            onPressed: () => _openEditSheet(assignment),
            tooltip: 'Edit assignment',
            color: colors.textPrimary,
            icon: const Icon(Icons.edit_outlined),
          ),
          DeleteOverflowMenu(
            label: 'Delete assignment',
            onDelete: () => _handleDelete(assignment),
          ),
        ],
      ),
    );
  }

  Widget _buildSubtasksSection(Assignment assignment) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          title: 'Subtasks',
          actionLabel: '+ Add subtask',
          onActionTap: () => _openSubtaskSheet(assignment),
        ),
        if (assignment.subtasks.isEmpty)
          const EmptyState(
            message: 'No subtasks yet.\nTap + Add subtask to break this assignment down.',
          )
        else
          for (int i = 0; i < assignment.subtasks.length; i++) ...[
            if (i > 0) const SizedBox(height: AppTokens.space8),
            SubtaskTile(
              subtask: assignment.subtasks[i],
              onTap: () =>
                  _handleToggleSubtask(assignment, assignment.subtasks[i]),
              onEdit: () => _openSubtaskSheet(
                assignment,
                existingSubtask: assignment.subtasks[i],
              ),
              onDelete: () =>
                  _handleDeleteSubtask(assignment, assignment.subtasks[i]),
            ),
          ],
      ],
    );
  }

  Widget _buildMissingState(AppColors colors) {
    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: () =>
                    Navigator.of(context)
                        .pop(const AssignmentDetailResult.changed()),
                tooltip: 'Back',
                icon: const Icon(Icons.arrow_back),
              ),
            ),
            const Expanded(
              child: EmptyState(
                message: 'This assignment is no longer available.',
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final assignment = _currentAssignment();
    if (assignment == null) {
      return _buildMissingState(colors);
    }

    final status = widget.assignmentService.statusOf(assignment, _now());
    final showAllDoneBanner =
        widget.assignmentService.allSubtasksDone(assignment.id) &&
        !assignment.isCompleted;

    return Scaffold(
      backgroundColor: colors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(colors, textTheme, assignment),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(
                  AppTokens.screenPadding,
                  AppTokens.space8,
                  AppTokens.screenPadding,
                  AppTokens.space32,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AssignmentSummaryCard(
                      assignment: assignment,
                      status: status,
                    ),
                    const SizedBox(height: AppTokens.sectionGap),
                    _buildSubtasksSection(assignment),
                    const SizedBox(height: AppTokens.sectionGap),
                    // Keep the Subtasks section and complete button in a stable spot.
                    if (assignment.isCompleted)
                      const AssignmentCompletedBanner()
                    else ...[
                      if (showAllDoneBanner) ...[
                        const AllSubtasksDoneBanner(),
                        const SizedBox(height: AppTokens.space12),
                      ],
                      PrimaryButton(
                        label: 'Mark Assignment Complete',
                        onPressed: () => _handleComplete(assignment),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
