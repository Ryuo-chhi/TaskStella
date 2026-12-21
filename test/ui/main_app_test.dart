import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:task_stella/main.dart';
import 'package:task_stella/ui/screens/app_shell.dart';
import 'package:task_stella/ui/screens/onboarding/onboarding_screen.dart';
import 'package:task_stella/ui/screens/welcome/welcome_screen.dart';
import 'package:task_stella/ui/widgets/bottom_nav_bar.dart';

void main() {
  testWidgets('first launch shows onboarding and saves completion flag', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const MainApp());
    expect(find.byType(WelcomeScreen), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();

    expect(find.byType(AppShell), findsOneWidget);
    expect(find.byType(BottomNavBar), findsOneWidget);

    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('onboarding_completed'), isTrue);
  });

  testWidgets('returning launch skips onboarding and goes straight to home', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({'onboarding_completed': true});

    await tester.pumpWidget(const MainApp());
    expect(find.byType(WelcomeScreen), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsNothing);
    expect(find.byType(AppShell), findsOneWidget);
    expect(find.byType(BottomNavBar), findsOneWidget);
  });
}
