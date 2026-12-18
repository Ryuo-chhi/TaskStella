import 'package:flutter/material.dart';

import 'ui/screens/onboarding/onboarding_screen.dart';
import 'ui/theme/app_theme.dart';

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
  bool _onboardingCompleted = false;

  void _completeOnboarding() {
    setState(() {
      _onboardingCompleted = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TaskStella',
      theme: AppTheme.light(),
      home: _onboardingCompleted
          ? const Scaffold(body: Center(child: Text('Home Placeholder')))
          : OnboardingScreen(onComplete: _completeOnboarding),
    );
  }
}
