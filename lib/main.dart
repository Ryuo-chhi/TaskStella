import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'ui/screens/onboarding/onboarding_screen.dart';
import 'ui/screens/welcome/welcome_screen.dart';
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

  @override
  void initState() {
    super.initState();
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
    return const Scaffold(
      key: ValueKey('home'),
      body: Center(child: Text('Home Placeholder')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TaskStella',
      theme: AppTheme.light(fontFamily: 'Nunito'),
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
