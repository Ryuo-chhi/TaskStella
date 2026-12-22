import 'dart:async';

import 'package:flutter/material.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';

/// Simple welcome / splash screen for TaskStella.
///
/// If [onComplete] is provided, it runs once after [duration].
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({
    super.key,
    this.onComplete,
    this.duration = const Duration(seconds: 2),
  });

  final VoidCallback? onComplete;
  final Duration duration;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  Timer? _timer;

  // Start the timer when the screen first opens.
  @override
  void initState() {
    super.initState();
    if (widget.onComplete != null) {
      _timer = Timer(widget.duration, _handleComplete);
    }
  }

  // Call onComplete only if this screen is still on screen.
  void _handleComplete() {
    if (!mounted) {
      return;
    }
    widget.onComplete?.call();
  }

  // Cancel the timer when the screen is closed.
  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.screenPadding,
              vertical: AppTokens.space24,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // App title
                Text(
                  'TaskStella',
                  textAlign: TextAlign.center,
                  style: textTheme.displayLarge?.copyWith(
                    color: colors.primary,
                  ),
                ),
                const SizedBox(height: AppTokens.space12),
                // Tagline
                Text(
                  'Study calmly. Grow steadily.',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: AppTokens.space32 * 2),
                // Mascot illustration
                Image.asset(
                  'assets/mascots/image_welcome.png',
                  width: 248,
                  fit: BoxFit.contain,
                  semanticLabel: 'TaskStella frog mascot reading a book',
                ),
                const SizedBox(height: AppTokens.space32 + AppTokens.space16),
                // Status text
                Text(
                  'Getting your plan ready',
                  textAlign: TextAlign.center,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
