import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_stella/ui/screens/welcome/welcome_screen.dart';
import 'package:task_stella/ui/theme/app_theme.dart';

void main() {
  Widget buildSubject({
    VoidCallback? onComplete,
    Duration duration = const Duration(seconds: 2),
    TextScaler? textScaler,
  }) {
    final app = MaterialApp(
      theme: AppTheme.light(),
      home: WelcomeScreen(onComplete: onComplete, duration: duration),
    );
    if (textScaler == null) {
      return app;
    }
    return MediaQuery(
      data: MediaQueryData(textScaler: textScaler),
      child: app,
    );
  }

  testWidgets('renders title, subtitle, mascot image, and status text', (
    tester,
  ) async {
    await tester.pumpWidget(buildSubject());
    await tester.pumpAndSettle();

    expect(find.text('TaskStella'), findsOneWidget);
    expect(find.text('Study calmly. Grow steadily.'), findsOneWidget);
    expect(find.text('Getting your plan ready'), findsOneWidget);

    final image = tester.widget<Image>(find.byType(Image));
    expect(image.image, const AssetImage('assets/mascots/image_welcome.png'));
  });

  testWidgets('calls onComplete after duration elapses', (tester) async {
    var completed = false;
    const duration = Duration(milliseconds: 500);

    await tester.pumpWidget(
      buildSubject(onComplete: () => completed = true, duration: duration),
    );

    expect(completed, isFalse);

    await tester.pump(const Duration(milliseconds: 499));
    expect(completed, isFalse);

    await tester.pump(const Duration(milliseconds: 1));
    expect(completed, isTrue);
  });

  testWidgets('cancels timer cleanly when disposed before duration elapses', (
    tester,
  ) async {
    var completed = false;

    await tester.pumpWidget(
      buildSubject(
        onComplete: () => completed = true,
        duration: const Duration(seconds: 2),
      ),
    );

    await tester.pumpWidget(const MaterialApp(home: SizedBox.shrink()));
    await tester.pump(const Duration(seconds: 3));

    expect(completed, isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('renders cleanly on compact 360x640 viewport with large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      buildSubject(textScaler: const TextScaler.linear(1.8)),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('TaskStella'), findsOneWidget);
    expect(find.text('Study calmly. Grow steadily.'), findsOneWidget);
    expect(find.text('Getting your plan ready'), findsOneWidget);
  });
}
