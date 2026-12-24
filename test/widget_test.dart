// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:task_stella/main.dart';

void main() {
  testWidgets('MainApp renders WelcomeScreen', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});

    // Build our app and trigger a frame.
    await tester.pumpWidget(const MainApp());

    // Verify that the welcome screen is shown initially.
    expect(find.text('TaskStella'), findsOneWidget);
    expect(find.text('Study calmly. Grow steadily.'), findsOneWidget);

    // Unmount so WelcomeScreen's splash timer is cancelled cleanly.
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
