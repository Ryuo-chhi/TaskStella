import 'package:flutter/material.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';
import 'package:task_stella/ui/widgets/primary_button.dart';

/// Friendly empty message shown when a list has no items yet.
class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
    required this.message,
    this.imageAsset = defaultMascotAsset,
    this.imageWidth = AppTokens.space32 * 5,
    this.icon = Icons.inbox_outlined,
    this.actionLabel,
    this.onAction,
  });

  static const String defaultMascotAsset = 'assets/mascots/image_onboarding-2.png';

  final String message;
  final String? imageAsset;
  final double imageWidth;
  final IconData icon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (imageAsset != null)
              Image.asset(
                imageAsset!,
                width: imageWidth,
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              )
            else
              Container(
                width: AppTokens.space32 * 2,
                height: AppTokens.space32 * 2,
                decoration: BoxDecoration(
                  color: colors.tintSage,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  size: AppTokens.space32,
                  color: colors.primary,
                ),
              ),
            const SizedBox(height: AppTokens.space16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: textTheme.bodyMedium?.copyWith(
                color: colors.textSecondary,
              ),
            ),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: AppTokens.space16),
              PrimaryButton(
                label: actionLabel!,
                onPressed: onAction,
                isFullWidth: false,
                isCompact: true,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
