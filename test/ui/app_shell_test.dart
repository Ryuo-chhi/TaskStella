import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_stella/service/assignment_service.dart';
import 'package:task_stella/service/focus_service.dart';
import 'package:task_stella/service/shop_service.dart';
import 'package:task_stella/service/task_service.dart';
import 'package:task_stella/service/wallet_service.dart';
import 'package:task_stella/ui/screens/app_shell.dart';
import 'package:task_stella/ui/screens/focus/focus_setup_screen.dart';
import 'package:task_stella/ui/screens/home/home_screen.dart';
import 'package:task_stella/ui/screens/planner/planner_tasks_screen.dart';
import 'package:task_stella/ui/screens/shop/shop_screen.dart';
import 'package:task_stella/ui/theme/app_theme.dart';
import 'package:task_stella/ui/widgets/bottom_nav_bar.dart';

Widget _buildTestShell({int initialIndex = 0}) {
  final walletService = WalletService();
  final shopService = ShopService(
    walletService: walletService,
    catalog: const [],
  );
  final focusService = FocusService(
    walletService: walletService,
    shopService: shopService,
  );
  final taskService = TaskService();
  final assignmentService = AssignmentService();

  return MaterialApp(
    theme: AppTheme.light(),
    home: AppShell(
      walletService: walletService,
      shopService: shopService,
      focusService: focusService,
      taskService: taskService,
      assignmentService: assignmentService,
      initialIndex: initialIndex,
    ),
  );
}

int _currentTabIndex(WidgetTester tester) {
  return tester.widget<BottomNavBar>(find.byType(BottomNavBar)).currentIndex;
}

void main() {
  testWidgets('starts on Home tab by default', (tester) async {
    await tester.pumpWidget(_buildTestShell());

    expect(_currentTabIndex(tester), 0);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Ready to focus?'), findsOneWidget);
  });

  testWidgets(
    'Home Start focus switches to Focus tab and static See all stays on Home',
    (tester) async {
      await tester.pumpWidget(_buildTestShell());

      // Static "See all" buttons do not navigate away from Home.
      await tester.ensureVisible(find.text('See all').first);
      await tester.tap(find.text('See all').first);
      await tester.pumpAndSettle();
      expect(_currentTabIndex(tester), 0);

      await tester.ensureVisible(find.text('See all').last);
      await tester.tap(find.text('See all').last);
      await tester.pumpAndSettle();
      expect(_currentTabIndex(tester), 0);

      // Start focus switches to Focus tab (index 2).
      await tester.ensureVisible(find.text('Start focus'));
      await tester.tap(find.text('Start focus'));
      await tester.pumpAndSettle();
      expect(_currentTabIndex(tester), 2);
      expect(find.byType(FocusSetupScreen), findsOneWidget);
    },
  );

  testWidgets(
    'switches tabs across all 5 destinations and shows Coming soon on Profile',
    (tester) async {
      await tester.pumpWidget(_buildTestShell());

      // Tap Planner (index 1).
      await tester.tap(find.text('Planner'));
      await tester.pumpAndSettle();
      expect(_currentTabIndex(tester), 1);
      expect(find.byType(PlannerTasksScreen), findsOneWidget);
      expect(find.text('Tasks'), findsOneWidget);
      expect(find.text('Planner'), findsNWidgets(2)); // header + bottom nav

      // Tap the elevated center Focus button (index 2).
      await tester.tap(find.byIcon(Icons.timer_outlined).last);
      await tester.pumpAndSettle();
      expect(_currentTabIndex(tester), 2);
      expect(find.byType(FocusSetupScreen), findsOneWidget);

      // Tap Shop (index 3) in BottomNavBar.
      await tester.tap(
        find.descendant(
          of: find.byType(BottomNavBar),
          matching: find.text('Shop'),
        ),
      );
      await tester.pumpAndSettle();
      expect(_currentTabIndex(tester), 3);
      expect(find.byType(ShopScreen), findsOneWidget);

      // Tap Profile (index 4).
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(_currentTabIndex(tester), 4);
      expect(find.text('Coming soon'), findsOneWidget);

      // Tap Home (index 0) again.
      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      expect(_currentTabIndex(tester), 0);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.text('Ready to focus?'), findsOneWidget);
    },
  );

  testWidgets('respects initialIndex', (tester) async {
    await tester.pumpWidget(_buildTestShell(initialIndex: 3));

    expect(_currentTabIndex(tester), 3);
    expect(find.byType(ShopScreen), findsOneWidget);
  });

  testWidgets('renders cleanly on compact 360x640 viewport without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_buildTestShell());
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // Tap through each tab in BottomNavBar to ensure no layout overflow on narrow screens.
    for (final label in ['Planner', 'Focus', 'Shop', 'Profile', 'Home']) {
      await tester.tap(
        find.descendant(
          of: find.byType(BottomNavBar),
          matching: find.text(label),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    }
  });
}
