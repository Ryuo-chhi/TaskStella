import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_stella/model/assignment.dart';
import 'package:task_stella/model/assignment_status.dart';
import 'package:task_stella/model/priority.dart';
import 'package:task_stella/model/subtask.dart';
import 'package:task_stella/model/task.dart';
import 'package:task_stella/model/task_status.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_theme.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';
import 'package:task_stella/ui/widgets/app_text_field.dart';
import 'package:task_stella/ui/widgets/assignment_card.dart';
import 'package:task_stella/ui/widgets/chip_selector.dart';
import 'package:task_stella/ui/widgets/confirm_dialog.dart';
import 'package:task_stella/ui/widgets/date_picker_row.dart';
import 'package:task_stella/ui/widgets/destructive_text_button.dart';
import 'package:task_stella/ui/widgets/empty_state.dart';
import 'package:task_stella/ui/widgets/floating_add_button.dart';
import 'package:task_stella/ui/widgets/primary_button.dart';
import 'package:task_stella/ui/widgets/priority_pill.dart';
import 'package:task_stella/ui/widgets/progress_bar.dart';
import 'package:task_stella/ui/widgets/screen_header.dart';
import 'package:task_stella/ui/widgets/secondary_button.dart';
import 'package:task_stella/ui/widgets/section_header.dart';
import 'package:task_stella/ui/widgets/segmented_tabs.dart';
import 'package:task_stella/ui/widgets/status_chip.dart';
import 'package:task_stella/ui/widgets/task_card.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: AppTheme.light(),
    home: Scaffold(body: child),
  );
}

void main() {
  group('Buttons', () {
    testWidgets('PrimaryButton handles enabled, disabled, and tap', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(PrimaryButton(label: 'Save', onPressed: () => taps++)),
      );
      await tester.tap(find.text('Save'));
      expect(taps, 1);

      await tester.pumpWidget(
        _wrap(
          PrimaryButton(
            label: 'Save',
            isEnabled: false,
            onPressed: () => taps++,
          ),
        ),
      );
      await tester.tap(find.text('Save'));
      expect(taps, 1);
    });

    testWidgets('PrimaryButton supports compact content-sized layout', (
      tester,
    ) async {
      const containerWidth = 400.0;
      await tester.pumpWidget(
        _wrap(
          Center(
            child: SizedBox(
              width: containerWidth,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PrimaryButton(
                    key: const Key('full'),
                    label: 'Add task',
                    onPressed: () {},
                  ),
                  PrimaryButton(
                    key: const Key('compact'),
                    label: 'Add task',
                    onPressed: () {},
                    isFullWidth: false,
                    isCompact: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      final fullSize = tester.getSize(find.byKey(const Key('full')));
      final compactSize = tester.getSize(find.byKey(const Key('compact')));

      expect(fullSize.width, containerWidth);
      expect(compactSize.width, lessThan(fullSize.width));
      expect(compactSize.height, AppTokens.minTouchTarget);
    });

    testWidgets('SecondaryButton handles tap, white style, and disabled', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        _wrap(
          SecondaryButton(
            label: 'Spend coins',
            isWhite: true,
            onPressed: () => taps++,
          ),
        ),
      );
      await tester.tap(find.text('Spend coins'));
      expect(taps, 1);

      await tester.pumpWidget(
        _wrap(
          SecondaryButton(
            label: 'Spend coins',
            isEnabled: false,
            onPressed: () => taps++,
          ),
        ),
      );
      await tester.tap(find.text('Spend coins'));
      expect(taps, 1);
    });

    testWidgets('DestructiveTextButton and FloatingAddButton trigger taps', (
      tester,
    ) async {
      var deleteTaps = 0;
      var addTaps = 0;
      await tester.pumpWidget(
        _wrap(
          Column(
            children: [
              DestructiveTextButton(
                label: 'Delete',
                icon: Icons.delete_outline,
                onPressed: () => deleteTaps++,
              ),
              FloatingAddButton(onPressed: () => addTaps++),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Delete'));
      await tester.tap(find.byType(FloatingAddButton));
      expect(deleteTaps, 1);
      expect(addTaps, 1);
    });
  });

  group('Headers and Navigation', () {
    testWidgets('ScreenHeader shows title, close, and trailing widget', (
      tester,
    ) async {
      var closed = false;
      await tester.pumpWidget(
        _wrap(
          ScreenHeader(
            title: 'Tasks',
            trailing: const Text('120'),
            onClose: () => closed = true,
          ),
        ),
      );

      expect(find.text('Tasks'), findsOneWidget);
      expect(find.text('120'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close));
      expect(closed, isTrue);
    });

    testWidgets('SectionHeader triggers action tap', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        _wrap(
          SectionHeader(
            title: 'Today',
            actionLabel: 'See all',
            onActionTap: () => tapped = true,
          ),
        ),
      );

      await tester.tap(find.text('See all'));
      expect(tapped, isTrue);
    });

    testWidgets('SegmentedTabs calls onSelected with tapped index', (
      tester,
    ) async {
      int? selected;
      await tester.pumpWidget(
        _wrap(
          SegmentedTabs(
            tabs: const ['Tasks', 'Assignments'],
            selectedIndex: 0,
            onSelected: (index) => selected = index,
          ),
        ),
      );

      await tester.tap(find.text('Assignments'));
      expect(selected, 1);
    });
  });

  group('Inputs', () {
    testWidgets('AppTextField displays label and inline error with icon', (
      tester,
    ) async {
      final controller = TextEditingController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        _wrap(
          AppTextField(
            label: 'Title',
            controller: controller,
            hintText: 'What do you need to do?',
            errorText: 'Add a title so you can find this task later.',
          ),
        ),
      );

      expect(find.text('Title'), findsOneWidget);
      expect(
        find.text('Add a title so you can find this task later.'),
        findsOneWidget,
      );
      expect(find.byIcon(Icons.error_outline), findsOneWidget);
    });

    testWidgets('DatePickerRow clears optional date and displays error', (
      tester,
    ) async {
      DateTime? updated = DateTime(2026, 12, 21);
      await tester.pumpWidget(
        _wrap(
          DatePickerRow(
            label: 'Due date',
            selectedDate: updated,
            onDateChanged: (date) => updated = date,
            errorText: 'Due date required',
          ),
        ),
      );

      expect(find.text('Due date'), findsOneWidget);
      expect(find.text('Dec 21, 2026'), findsOneWidget);
      expect(find.text('Due date required'), findsOneWidget);
      expect(find.byIcon(Icons.error_outline), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close));
      expect(updated, isNull);
    });

    testWidgets('ChipSelector selects tapped option and renders check mark', (
      tester,
    ) async {
      Priority? picked;
      await tester.pumpWidget(
        _wrap(
          ChipSelector<Priority>(
            label: 'Priority',
            options: Priority.values,
            selectedOption: Priority.medium,
            labelBuilder: (p) => p.name,
            iconBuilder: (_) => Icons.flag_outlined,
            onSelected: (p) => picked = p,
          ),
        ),
      );

      expect(find.byIcon(Icons.check_rounded), findsOneWidget);
      await tester.tap(find.text('high'));
      expect(picked, Priority.high);
    });
  });

  group('Indicators', () {
    testWidgets('PriorityPill renders flag icon and label for each priority', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          const Column(
            children: [
              PriorityPill(priority: Priority.low),
              PriorityPill(priority: Priority.medium),
              PriorityPill(priority: Priority.high, tinted: true),
            ],
          ),
        ),
      );

      expect(find.text('Low'), findsOneWidget);
      expect(find.text('Medium'), findsOneWidget);
      expect(find.text('High'), findsOneWidget);
      expect(find.byIcon(Icons.flag_outlined), findsNWidgets(3));
    });

    testWidgets('StatusChip maps assignment and focus timer statuses', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrap(
          Column(
            children: [
              ...AssignmentStatus.values.map(StatusChip.fromAssignmentStatus),
              const StatusChip(
                label: 'Active',
                icon: Icons.play_arrow_outlined,
                variant: StatusChipVariant.active,
              ),
              const StatusChip(
                label: 'Paused',
                icon: Icons.pause_rounded,
                variant: StatusChipVariant.paused,
              ),
            ],
          ),
        ),
      );

      expect(find.text('Upcoming'), findsOneWidget);
      expect(find.text('In Progress'), findsOneWidget);
      expect(find.text('Overdue'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);
      expect(find.text('Paused'), findsOneWidget);
    });

    testWidgets('ProgressBar clamps ratio between 0 and 1', (tester) async {
      await tester.pumpWidget(
        _wrap(const ProgressBar(ratio: 1.8, label: '2/2 subtasks')),
      );

      final bar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(bar.value, 1.0);
      expect(find.text('2/2 subtasks'), findsOneWidget);

      await tester.pumpWidget(_wrap(const ProgressBar(ratio: -0.5)));
      final lowBar = tester.widget<LinearProgressIndicator>(
        find.byType(LinearProgressIndicator),
      );
      expect(lowBar.value, 0.0);
    });
  });

  group('Cards and Feedback', () {
    testWidgets('TaskCard triggers toggle, tap, and delete callbacks', (
      tester,
    ) async {
      var toggled = false;
      var tapped = false;
      var deleted = false;
      final task = Task(title: 'Read Chapter 4', priority: Priority.high);

      await tester.pumpWidget(
        _wrap(
          TaskCard(
            task: task,
            onToggle: () => toggled = true,
            onTap: () => tapped = true,
            onDelete: () => deleted = true,
          ),
        ),
      );

      await tester.tap(find.byType(Checkbox));
      await tester.tap(find.text('Read Chapter 4'));
      await tester.tap(find.byIcon(Icons.delete_outline));

      expect(toggled, isTrue);
      expect(tapped, isTrue);
      expect(deleted, isTrue);
      expect(find.text('No due date'), findsOneWidget);
    });

    testWidgets('AssignmentCard shows progress and overdue styling', (
      tester,
    ) async {
      var tapped = false;
      final assignment = Assignment(
        title: 'Database ERD',
        dueDate: DateTime(2026, 12, 1),
        priority: Priority.high,
        subtasks: [
          Subtask(title: 'Step 1').copyWith(status: TaskStatus.done),
          Subtask(title: 'Step 2'),
        ],
      );

      await tester.pumpWidget(
        _wrap(
          AssignmentCard(
            assignment: assignment,
            status: AssignmentStatus.overdue,
            onTap: () => tapped = true,
          ),
        ),
      );

      expect(find.text('1/2 subtasks'), findsOneWidget);
      expect(find.text('Overdue'), findsOneWidget);
      final dueText = tester.widget<Text>(find.text('Due Dec 1, 2026'));
      expect(dueText.style?.color, AppColors.creamMeadow.alert);

      await tester.tap(find.text('Database ERD'));
      expect(tapped, isTrue);
    });

    testWidgets('EmptyState triggers action callback and renders mascot by default', (tester) async {
      var tapped = false;
      const containerWidth = 400.0;
      await tester.pumpWidget(
        _wrap(
          Center(
            child: SizedBox(
              width: containerWidth,
              child: EmptyState(
                message: 'No tasks yet.',
                actionLabel: 'Add Task',
                onAction: () => tapped = true,
              ),
            ),
          ),
        ),
      );

      final image = tester.widget<Image>(find.byType(Image));
      expect(
        image.image,
        const AssetImage(EmptyState.defaultMascotAsset),
      );
      expect(find.byType(Icon), findsNothing);

      final buttonSize = tester.getSize(find.byType(PrimaryButton));
      expect(
        buttonSize.width,
        lessThan(containerWidth - AppTokens.space24 * 2),
      );
      expect(buttonSize.height, AppTokens.minTouchTarget);

      await tester.tap(find.text('Add Task'));
      expect(tapped, isTrue);
    });

    testWidgets('EmptyState falls back to icon when imageAsset is null', (tester) async {
      await tester.pumpWidget(
        _wrap(
          const EmptyState(
            message: 'No flagged items.',
            imageAsset: null,
            icon: Icons.flag_outlined,
          ),
        ),
      );

      expect(find.byType(Image), findsNothing);
      expect(find.byIcon(Icons.flag_outlined), findsOneWidget);
    });

    testWidgets('ConfirmDialog returns true on confirm and false on cancel', (
      tester,
    ) async {
      bool? result;
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                result = await ConfirmDialog.show(
                  context,
                  title: 'Delete task?',
                  message: 'This cannot be undone.',
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete'));
      await tester.pumpAndSettle();
      expect(result, isTrue);

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(result, isFalse);
    });

    testWidgets('renders cleanly at 360dp width without overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final task = Task(
        title: 'Long task title to check wrapping safely on narrow screens',
        priority: Priority.high,
        dueDate: DateTime(2026, 12, 21, 16, 0),
      );
      final assignment = Assignment(
        title: 'Long assignment title to verify narrow screen layout safety',
        dueDate: DateTime(2026, 12, 25),
        priority: Priority.medium,
        subtasks: [Subtask(title: 'Draft')],
      );

      await tester.pumpWidget(
        _wrap(
          SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                SegmentedTabs(
                  tabs: const ['Tasks', 'Assignments'],
                  selectedIndex: 1,
                  onSelected: (_) {},
                ),
                const SizedBox(height: 16),
                SegmentedTabs(
                  tabs: const [
                    'All',
                    'Upcoming',
                    'In Progress',
                    'Overdue',
                    'Completed',
                  ],
                  selectedIndex: 2,
                  onSelected: (_) {},
                ),
                const SizedBox(height: 16),
                TaskCard(
                  task: task,
                  onToggle: () {},
                  onTap: () {},
                  onDelete: () {},
                ),
                const SizedBox(height: 16),
                AssignmentCard(
                  assignment: assignment,
                  status: AssignmentStatus.inProgress,
                  onTap: () {},
                ),
              ],
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
    });
  });
}
