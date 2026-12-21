import 'package:flutter/material.dart';
import 'package:task_stella/model/priority.dart';
import 'package:task_stella/model/task.dart';
import 'package:task_stella/model/task_status.dart';
import 'package:task_stella/service/task_service.dart';
import 'package:task_stella/service/wallet_service.dart';
import 'package:task_stella/ui/screens/planner/add_edit_task_screen.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';
import 'package:task_stella/ui/widgets/coin_chip.dart';
import 'package:task_stella/ui/widgets/date_format_helper.dart';
import 'package:task_stella/ui/widgets/empty_state.dart';
import 'package:task_stella/ui/widgets/floating_add_button.dart';
import 'package:task_stella/ui/widgets/segmented_tabs.dart';
import 'package:task_stella/ui/widgets/task_card.dart';
import 'package:task_stella/ui/widgets/week_strip.dart';

/// Daily task management screen (US-01) matching the FigCraft `"Zin"` design.
class PlannerTasksScreen extends StatefulWidget {
  const PlannerTasksScreen({
    super.key,
    required this.taskService,
    required this.walletService,
    this.nowProvider,
  });

  final TaskService taskService;
  final WalletService walletService;
  final DateTime Function()? nowProvider;

  @override
  State<PlannerTasksScreen> createState() => _PlannerTasksScreenState();
}

class _PlannerTasksScreenState extends State<PlannerTasksScreen> {
  static const List<String> _plannerTabs = ['Tasks', 'Assignments'];

  int _selectedPlannerTab = 0;
  late DateTime _selectedDate;
  int _selectedFilterIndex = 0;

  @override
  void initState() {
    super.initState();
    _selectedDate = _now();
  }

  DateTime _now() => (widget.nowProvider ?? DateTime.now)();

  bool _isSameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  String _dateChipLabel() {
    return _isSameDay(_selectedDate, _now())
        ? 'Today'
        : formatShortDate(_selectedDate);
  }

  List<Task> _filteredTasks() {
    return switch (_selectedFilterIndex) {
      0 => widget.taskService.tasks,
      1 => widget.taskService.tasksForDate(_selectedDate),
      2 => widget.taskService.tasksByFilter(priority: Priority.high),
      3 => widget.taskService.tasksByFilter(status: TaskStatus.done),
      _ => widget.taskService.tasks,
    };
  }

  Future<void> _openAddEditTask([Task? existingTask]) async {
    final colors = AppColors.of(context);
    final result = await showModalBottomSheet<AddEditTaskResult>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: colors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppTokens.radiusSheet),
        ),
      ),
      builder: (_) => AddEditTaskScreen(
        taskService: widget.taskService,
        existingTask: existingTask,
      ),
    );
    if (result != null && result.didChange && mounted) {
      setState(() {});
      final deletedTask = result.deletedTask;
      if (deletedTask != null) {
        final messenger = ScaffoldMessenger.of(context);
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text('Deleted "${deletedTask.title}"'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () {
                widget.taskService.restoreTask(
                  deletedTask,
                  index: result.deletedIndex,
                );
                if (mounted) {
                  setState(() {});
                }
              },
            ),
          ),
        );
      }
    }
  }

  void _toggleTask(Task task) {
    try {
      if (task.isCompleted) {
        widget.taskService.uncompleteTask(task.id);
      } else {
        widget.taskService.completeTask(task.id);
      }
      setState(() {});
    } on ArgumentError {
      setState(() {});
    }
  }

  Widget _buildFilterChip({
    required AppColors colors,
    required TextTheme textTheme,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: AppTokens.minTouchTarget,
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16),
        decoration: BoxDecoration(
          color: isSelected ? colors.primary : colors.surface,
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isSelected) ...[
              Icon(
                Icons.check_rounded,
                size: AppTokens.space16,
                color: colors.onPrimary,
              ),
              const SizedBox(width: AppTokens.space8),
            ],
            Text(
              label,
              style: textTheme.labelMedium?.copyWith(
                color: isSelected ? colors.onPrimary : colors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    if (widget.taskService.tasks.isEmpty || _selectedFilterIndex == 0) {
      return EmptyState(
        message:
            'No tasks yet.\nAdd your first one to stay on top of your day.',
        icon: Icons.task_alt_outlined,
        actionLabel: 'Add task',
        onAction: () => _openAddEditTask(),
      );
    }

    return switch (_selectedFilterIndex) {
      1 => EmptyState(
        message: 'No tasks due on this day.',
        icon: Icons.today_outlined,
        actionLabel: 'Add task',
        onAction: () => _openAddEditTask(),
      ),
      2 => const EmptyState(
        message: 'No high-priority tasks.',
        icon: Icons.flag_outlined,
      ),
      3 => const EmptyState(
        message: 'No completed tasks yet.',
        icon: Icons.check_circle_outline,
      ),
      _ => EmptyState(
        message:
            'No tasks yet.\nAdd your first one to stay on top of your day.',
        icon: Icons.task_alt_outlined,
        actionLabel: 'Add task',
        onAction: () => _openAddEditTask(),
      ),
    };
  }

  Widget _buildTasksBody(AppColors colors, TextTheme textTheme) {
    final referenceNow = _now();
    final tasks = _filteredTasks();
    final filterLabels = [
      'All',
      _dateChipLabel(),
      'High priority',
      'Completed',
    ];

    return Column(
      children: [
        const SizedBox(height: AppTokens.space16),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.screenPadding,
          ),
          child: WeekStrip(
            selectedDate: _selectedDate,
            onDateSelected: (date) {
              setState(() {
                _selectedDate = date;
                _selectedFilterIndex = 1;
              });
            },
          ),
        ),
        const SizedBox(height: AppTokens.space16),
        Align(
          alignment: Alignment.centerLeft,
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.screenPadding,
            ),
            child: Row(
              children: [
                for (int i = 0; i < filterLabels.length; i++) ...[
                  if (i > 0) const SizedBox(width: AppTokens.space8),
                  _buildFilterChip(
                    colors: colors,
                    textTheme: textTheme,
                    label: filterLabels[i],
                    isSelected: _selectedFilterIndex == i,
                    onTap: () {
                      setState(() {
                        _selectedFilterIndex = i;
                      });
                    },
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: AppTokens.space16),
        Expanded(
          child: tasks.isEmpty
              ? Center(child: SingleChildScrollView(child: _buildEmptyState()))
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppTokens.screenPadding,
                    0,
                    AppTokens.screenPadding,
                    AppTokens.space32 * 3,
                  ),
                  itemCount: tasks.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppTokens.space12),
                  itemBuilder: (context, index) {
                    final task = tasks[index];
                    return TaskCard(
                      task: task,
                      now: referenceNow,
                      onToggle: () => _toggleTask(task),
                      onTap: () => _openAddEditTask(task),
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
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: colors.background,
      floatingActionButton: _selectedPlannerTab == 0
          ? FloatingAddButton(
              tooltip: 'Add task',
              onPressed: () => _openAddEditTask(),
            )
          : null,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppTokens.screenPadding,
                AppTokens.space16,
                AppTokens.screenPadding,
                AppTokens.space12,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Planner', style: textTheme.headlineLarge),
                        const SizedBox(height: AppTokens.space4),
                        Text(
                          formatMonthYear(_selectedDate),
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppTokens.space12),
                  CoinChip(amount: widget.walletService.balance),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppTokens.screenPadding,
              ),
              child: SegmentedTabs(
                tabs: _plannerTabs,
                selectedIndex: _selectedPlannerTab,
                onSelected: (index) {
                  setState(() {
                    _selectedPlannerTab = index;
                  });
                },
              ),
            ),
            Expanded(
              child: switch (_selectedPlannerTab) {
                0 => _buildTasksBody(colors, textTheme),
                1 => const Center(
                  child: SingleChildScrollView(
                    child: EmptyState(
                      message: 'Assignments are coming in Phase 5.',
                      icon: Icons.assignment_outlined,
                    ),
                  ),
                ),
                _ => _buildTasksBody(colors, textTheme),
              },
            ),
          ],
        ),
      ),
    );
  }
}
