import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'package:task_stella/ui/screens/onboarding/onboarding_screen.dart';
import 'package:task_stella/ui/theme/app_theme.dart';

void main() {
  Widget buildSubject({required VoidCallback onComplete}) {
    return MaterialApp(
      theme: AppTheme.light(),
      home: OnboardingScreen(onComplete: onComplete),
    );
  }

  testWidgets('renders slide 1 with indicator, Skip, and Next', (
    tester,
  ) async {
    await tester.pumpWidget(buildSubject(onComplete: () {}));

    expect(find.text('Plan your studies'), findsOneWidget);
    expect(find.byType(SmoothPageIndicator), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(find.text('Get Started'), findsNothing);
  });

  testWidgets('steps through 3 slides and invokes onComplete on Get Started', (
    tester,
  ) async {
    var completed = false;
    await tester.pumpWidget(buildSubject(onComplete: () => completed = true));

    // Slide 1 -> Slide 2
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Focus without distractions'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
    expect(completed, isFalse);

    // Slide 2 -> Slide 3
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Earn coins & customize'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
    expect(find.text('Skip').hitTestable(), findsNothing);
    expect(completed, isFalse);

    // Complete onboarding
    await tester.tap(find.text('Get Started'));
    await tester.pump();
    expect(completed, isTrue);
  });

  testWidgets('tapping Skip invokes onComplete immediately', (tester) async {
    var completed = false;
    await tester.pumpWidget(buildSubject(onComplete: () => completed = true));

    await tester.tap(find.text('Skip'));
    await tester.pump();
    expect(completed, isTrue);
  });

  testWidgets('renders cleanly on compact 360x640 viewport without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(buildSubject(onComplete: () {}));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('Plan your studies'), findsOneWidget);
    expect(find.byType(SmoothPageIndicator), findsOneWidget);
  });
}
