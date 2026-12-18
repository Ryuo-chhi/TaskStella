import 'package:flutter/material.dart';

/// App [ThemeData] builder for TaskStella.
///
/// TODO: Configure `ColorScheme`, `TextTheme`, and attach `AppColors`
/// theme extension from `docs/07-design-tokens.md`.
abstract final class AppTheme {
  static ThemeData light() => ThemeData(useMaterial3: true);
}
