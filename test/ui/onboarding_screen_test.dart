import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_stella/ui/screens/onboarding/onboarding_screen.dart';
import 'package:task_stella/ui/theme/app_theme.dart';

void main() {
  testWidgets('OnboardingScreen placeholder renders and invokes onComplete', (
    tester,
  ) async {
    var completed = false;

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: OnboardingScreen(onComplete: () => completed = true),
      ),
    );

    expect(find.text('Onboarding Screen Placeholder'), findsOneWidget);

    await tester.tap(find.text('Get Started'));
    await tester.pump();

    expect(completed, isTrue);
  });

  // TODO: Add widget tests for 3-slide navigation, Skip, Back, and layout overflow.
}
