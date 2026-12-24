import 'package:flutter/material.dart';
import 'package:task_stella/service/assignment_service.dart';
import 'package:task_stella/service/focus_service.dart';
import 'package:task_stella/service/shop_service.dart';
import 'package:task_stella/service/task_service.dart';
import 'package:task_stella/service/wallet_service.dart';
import 'package:task_stella/ui/screens/focus/focus_setup_screen.dart';
import 'package:task_stella/ui/screens/home/home_screen.dart';
import 'package:task_stella/ui/screens/planner/planner_tasks_screen.dart';
import 'package:task_stella/ui/screens/shop/shop_screen.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';
import 'package:task_stella/ui/widgets/bottom_nav_bar.dart';

/// Main 5-tab frame shown after WelcomeScreen and OnboardingScreen.
///
/// The [BottomNavBar] stays fixed at the bottom while the `body` swaps
/// whenever `_currentIndex` changes. Using a `switch` builds the selected tab
/// fresh from the shared services so data stays up to date automatically.
class AppShell extends StatefulWidget {
  const AppShell({
    super.key,
    required this.walletService,
    required this.shopService,
    required this.focusService,
    required this.taskService,
    required this.assignmentService,
    this.onThemeChanged,
    this.initialIndex = 0,
  }) : assert(
         initialIndex >= 0 && initialIndex < _tabCount,
         'initialIndex must be between 0 and 4',
       );

  static const int _tabCount = 5;

  final WalletService walletService;
  final ShopService shopService;
  final FocusService focusService;
  final TaskService taskService;
  final AssignmentService assignmentService;
  final VoidCallback? onThemeChanged;
  final int initialIndex;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
  }

  // Called when the user taps a tab in BottomNavBar.
  void _selectTab(int index) {
    if (index < 0 || index >= AppShell._tabCount || index == _currentIndex) {
      return;
    }
    setState(() {
      _currentIndex = index;
    });
  }

  // Swap placeholder widgets for real screens as each phase is finished.
  Widget _buildTabBody() {
    return switch (_currentIndex) {
      0 => HomeScreen(
        walletService: widget.walletService,
        onOpenFocus: () => _selectTab(2),
      ),
      1 => PlannerTasksScreen(
        taskService: widget.taskService,
        assignmentService: widget.assignmentService,
        walletService: widget.walletService,
      ),
      2 => FocusSetupScreen(
        focusService: widget.focusService,
        shopService: widget.shopService,
        walletService: widget.walletService,
        taskService: widget.taskService,
        assignmentService: widget.assignmentService,
        onSelectTab: _selectTab,
      ),
      3 => ShopScreen(
        shopService: widget.shopService,
        walletService: widget.walletService,
        onThemeChanged: widget.onThemeChanged,
        onSelectTab: _selectTab,
      ),
      4 => const _TabPlaceholder(
        icon: Icons.person_outline,
        title: 'Profile',
        subtitle: 'Coming soon',
      ),
      _ => HomeScreen(
        walletService: widget.walletService,
        onOpenFocus: () => _selectTab(2),
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildTabBody(),
      bottomNavigationBar: BottomNavBar(
        currentIndex: _currentIndex,
        onTabSelected: _selectTab,
      ),
    );
  }
}

/// Temporary placeholder view used until each tab's real screen is built.
class _TabPlaceholder extends StatelessWidget {
  const _TabPlaceholder({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.screenPadding),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: AppTokens.space32 * 2,
                height: AppTokens.space32 * 2,
                decoration: BoxDecoration(
                  color: colors.tintSage,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: AppTokens.space32,
                  color: colors.primary,
                ),
              ),
              const SizedBox(height: AppTokens.space16),
              Text(
                title,
                textAlign: TextAlign.center,
                style: textTheme.headlineLarge,
              ),
              const SizedBox(height: AppTokens.space8),
              Text(
                subtitle,
                textAlign: TextAlign.center,
                style: textTheme.bodyMedium?.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
