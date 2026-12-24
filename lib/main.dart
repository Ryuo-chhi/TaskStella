import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/catalog/shop_catalog.dart';
import 'service/assignment_service.dart';
import 'service/focus_service.dart';
import 'service/shop_service.dart';
import 'service/task_service.dart';
import 'service/wallet_service.dart';
import 'ui/screens/app_shell.dart';
import 'ui/screens/onboarding/onboarding_screen.dart';
import 'ui/screens/welcome/welcome_screen.dart';
import 'ui/theme/app_colors.dart';
import 'ui/theme/app_theme.dart';
import 'ui/theme/app_tokens.dart';

void main() {
  runApp(const MainApp());
}

/// Root widget for TaskStella.
class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  static const String _onboardingKey = 'onboarding_completed';

  bool _welcomeCompleted = false;
  bool _prefsLoaded = false;
  bool _onboardingCompleted = false;

  // Shared services created once so every tab sees the same data.
  late final WalletService _walletService;
  late final ShopService _shopService;
  late final FocusService _focusService;
  late final TaskService _taskService;
  late final AssignmentService _assignmentService;

  @override
  void initState() {
    super.initState();
    // Order matters: ShopService needs WalletService, and FocusService needs both.
    final catalog = buildShopCatalog();
    _walletService = WalletService();
    _shopService = ShopService(
      walletService: _walletService,
      catalog: catalog,
    );
    for (final item in catalog.where((i) => i.isStarter)) {
      _shopService.equip(itemId: item.id);
    }
    _focusService = FocusService(
      walletService: _walletService,
      shopService: _shopService,
    );
    _taskService = TaskService();
    _assignmentService = AssignmentService();

    _loadOnboardingStatus();
  }

  // Read whether the user already finished onboarding on a previous launch.
  Future<void> _loadOnboardingStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final completed = prefs.getBool(_onboardingKey) ?? false;
    if (!mounted) {
      return;
    }
    setState(() {
      _onboardingCompleted = completed;
      _prefsLoaded = true;
    });
  }

  // Mark the welcome splash timer as finished.
  void _completeWelcome() {
    setState(() {
      _welcomeCompleted = true;
    });
  }

  // Save onboarding completion to device storage so it won't replay next launch.
  Future<void> _completeOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_onboardingKey, true);
    if (!mounted) {
      return;
    }
    setState(() {
      _onboardingCompleted = true;
    });
  }

  String _equippedThemeKey() {
    final themeId = _shopService.inventory.equippedThemeId;
    for (final item in _shopService.catalog) {
      if (item.id == themeId) return item.assetPath;
    }
    return AppColors.defaultThemeKey;
  }

  void _handleThemeChanged() {
    setState(() {});
  }

  // Pick which screen to display based on the current startup flags.
  Widget _buildCurrentScreen() {
    if (!_welcomeCompleted || !_prefsLoaded) {
      return WelcomeScreen(
        key: const ValueKey('welcome'),
        onComplete: _completeWelcome,
      );
    }
    if (!_onboardingCompleted) {
      return OnboardingScreen(
        key: const ValueKey('onboarding'),
        onComplete: _completeOnboarding,
      );
    }
    return AppShell(
      key: const ValueKey('app_shell'),
      walletService: _walletService,
      shopService: _shopService,
      focusService: _focusService,
      taskService: _taskService,
      assignmentService: _assignmentService,
      onThemeChanged: _handleThemeChanged,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TaskStella',
      theme: AppTheme.fromThemeKey(_equippedThemeKey(), fontFamily: 'Nunito'),
      // AnimatedSwitcher automatically fades between screens when the key changes.
      home: AnimatedSwitcher(
        duration: AppTokens.durationMotionLong,
        switchInCurve: AppTokens.curveMotion,
        switchOutCurve: AppTokens.curveMotion,
        child: _buildCurrentScreen(),
      ),
    );
  }
}
