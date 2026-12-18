import 'package:flutter/material.dart';

import '../../widgets/primary_button.dart';

/// Placeholder onboarding screen.
///
/// TODO: Implement 3-page `PageView` with `PageController`, `Skip` button,
/// page indicator dots, and `Next` / `Get Started` controls.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key, required this.onComplete});

  final VoidCallback onComplete;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Onboarding Screen Placeholder'),
              const SizedBox(height: 16),
              PrimaryButton(label: 'Get Started', onPressed: widget.onComplete),
            ],
          ),
        ),
      ),
    );
  }
}
