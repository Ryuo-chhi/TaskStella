import 'package:flutter/material.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';

/// Top header row for screens with a title and optional close or trailing widget.
class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    this.trailing,
    this.onClose,
  });

  final String title;
  final Widget? trailing;
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppTokens.screenPadding,
        AppTokens.space16,
        AppTokens.screenPadding,
        AppTokens.space12,
      ),
      child: Row(
        children: [
          if (onClose != null) ...[
            IconButton(
              onPressed: onClose,
              tooltip: 'Close',
              color: colors.textPrimary,
              icon: const Icon(Icons.close),
            ),
            const SizedBox(width: AppTokens.space4),
          ],
          Expanded(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.headlineLarge,
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: AppTokens.space12),
            trailing!,
          ],
        ],
      ),
    );
  }
}
