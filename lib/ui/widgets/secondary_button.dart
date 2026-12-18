import 'package:flutter/material.dart';

/// Placeholder secondary action button.
///
/// TODO: Style with `AppColors` and `AppTokens` (outlined pill, 48 dp min height).
class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.isEnabled = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isEnabled;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: isEnabled ? onPressed : null,
      child: Text(label),
    );
  }
}
