import 'package:flutter/material.dart';
import 'package:task_stella/model/assignment.dart';
import 'package:task_stella/model/assignment_status.dart';
import 'package:task_stella/service/assignment_service.dart';
import 'package:task_stella/service/wallet_service.dart';
import 'package:task_stella/ui/screens/assignments/add_edit_assignment_screen.dart';
import 'package:task_stella/ui/screens/assignments/assignment_detail_screen.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';
import 'package:task_stella/ui/widgets/assignment_card.dart';
import 'package:task_stella/ui/widgets/coin_chip.dart';
import 'package:task_stella/ui/widgets/empty_state.dart';
import 'package:task_stella/ui/widgets/filter_chip_row.dart';
import 'package:task_stella/ui/widgets/floating_add_button.dart';
import 'package:task_stella/ui/widgets/form_bottom_sheet.dart';
import 'package:task_stella/ui/widgets/screen_header.dart';

/// Assignment list screen (US-02).
///
/// Embedded inside Planner's `"Assignments"` tab by default (`showHeader: false`).
/// Pass `showHeader: true` to render it as a standalone screen.
class AssignmentsScreen extends StatefulWidget {
  const AssignmentsScreen({
    super.key,
    required this.assignmentService,
    required this.walletService,
    this.nowProvider,
    this.showHeader = false,
    this.onDataChanged,
  });

  final AssignmentService assignmentService;
  final WalletService walletService;
  final DateTime Function()? nowProvider;
  final bool showHeader;
  final VoidCallback? onDataChanged;

  /// Opens [AddEditAssignmentScreen] consistently using [FormBottomSheet.show].
  static Future<AddEditAssignmentResult?> showAddEditSheet(
    BuildContext context, {
    required AssignmentService assignmentService,
    Assignment? existingAssignment,
  }) {
    return FormBottomSheet.show<AddEditAssignmentResult>(
      context,
      builder: (_) => AddEditAssignmentScreen(
        assignmentService: assignmentService,
        existingAssignment: existingAssignment,
      ),
    );
  }

  @override
  State<AssignmentsScreen> createState() => _AssignmentsScreenState();
}

class _AssignmentsScreenState extends State<AssignmentsScreen> {
  static const List<String> _filterLabels = [
    'All',
    'Upcoming',
    'In Progress',
    'Overdue',
    'Completed',
  ];

  int _selectedFilterIndex = 0;

  DateTime _now() => (widget.nowProvider ?? DateTime.now)();

  List<Assignment> _filteredAssignments(DateTime referenceNow) {
    return switch (_selectedFilterIndex) {
      0 => widget.assignmentService.assignments,
      1 => widget.assignmentService.assignmentsByStatus(
        AssignmentStatus.upcoming,
        referenceNow,
      ),
      2 => widget.assignmentService.assignmentsByStatus(
        AssignmentStatus.inProgress,
        referenceNow,
      ),
      3 => widget.assignmentService.assignmentsByStatus(
        AssignmentStatus.overdue,
        referenceNow,
      ),
      4 => widget.assignmentService.assignmentsByStatus(
        AssignmentStatus.completed,
        referenceNow,
      ),
      _ => widget.assignmentService.assignments,
    };
  }

  Future<void> _openAddAssignment() async {
    final result = await AssignmentsScreen.showAddEditSheet(
      context,
      assignmentService: widget.assignmentService,
    );
    if (result != null && result.didChange && mounted) {
      setState(() {});
      widget.onDataChanged?.call();
    }
  }

  Future<void> _openDetail(Assignment assignment) async {
    final result = await Navigator.of(context).push<AssignmentDetailResult>(
      MaterialPageRoute(
        builder: (_) => AssignmentDetailScreen(
          assignmentService: widget.assignmentService,
          assignmentId: assignment.id,
          nowProvider: widget.nowProvider,
        ),
      ),
    );
    if (!mounted) {
      return;
    }

    setState(() {});
    widget.onDataChanged?.call();

    final deleted = result?.deletedAssignment;
    if (deleted != null) {
      _showUndoDeleteSnackBar(deleted, result?.deletedIndex);
    }
  }

  void _showUndoDeleteSnackBar(Assignment deleted, int? index) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('Deleted "${deleted.title}"'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            widget.assignmentService.restoreAssignment(deleted, index: index);
            if (mounted) {
              setState(() {});
              widget.onDataChanged?.call();
            }
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    if (widget.assignmentService.assignments.isEmpty ||
        _selectedFilterIndex == 0) {
      return EmptyState(
        message: 'No assignments yet.\nAdd one and break it into clear steps.',
        actionLabel: 'Add assignment',
        onAction: _openAddAssignment,
      );
    }

    return switch (_selectedFilterIndex) {
      1 => EmptyState(
        message: 'No upcoming assignments.',
        actionLabel: 'Add assignment',
        onAction: _openAddAssignment,
      ),
      2 => const EmptyState(
        message: 'No assignments in progress.',
      ),
      3 => const EmptyState(
        message: 'No overdue assignments.',
      ),
      4 => const EmptyState(
        message: 'No completed assignments yet.',
      ),
      _ => EmptyState(
        message: 'No assignments yet.\nAdd one and break it into clear steps.',
        actionLabel: 'Add assignment',
        onAction: _openAddAssignment,
      ),
    };
  }

  Widget _buildBody() {
    final referenceNow = _now();
    final assignments = _filteredAssignments(referenceNow);

    return Column(
      children: [
        const SizedBox(height: AppTokens.space16),
        FilterChipRow(
          labels: _filterLabels,
          selectedIndex: _selectedFilterIndex,
          onSelected: (index) {
            setState(() {
              _selectedFilterIndex = index;
            });
          },
        ),
        const SizedBox(height: AppTokens.space16),
        Expanded(
          child: assignments.isEmpty
              ? Center(child: SingleChildScrollView(child: _buildEmptyState()))
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppTokens.screenPadding,
                    0,
                    AppTokens.screenPadding,
                    AppTokens.space32 * 3,
                  ),
                  itemCount: assignments.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppTokens.space12),
                  itemBuilder: (context, index) {
                    final assignment = assignments[index];
                    final status = widget.assignmentService.statusOf(
                      assignment,
                      referenceNow,
                    );
                    return AssignmentCard(
                      assignment: assignment,
                      status: status,
                      onTap: () => _openDetail(assignment),
                    );
                  },
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    if (!widget.showHeader) {
      return _buildBody();
    }

    return Scaffold(
      backgroundColor: colors.background,
      floatingActionButton: FloatingAddButton(
        tooltip: 'Add assignment',
        onPressed: _openAddAssignment,
      ),
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            ScreenHeader(
              title: 'Assignments',
              trailing: CoinChip(amount: widget.walletService.balance),
            ),
            Expanded(child: _buildBody()),
          ],
        ),
      ),
    );
  }
}
