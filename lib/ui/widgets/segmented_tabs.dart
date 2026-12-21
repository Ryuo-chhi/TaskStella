import 'package:flutter/material.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';

/// White pill track with segmented tabs. The active segment uses primary fill.
class SegmentedTabs extends StatelessWidget {
  const SegmentedTabs({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onSelected,
  });

  final List<String> tabs;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    // Equal-width segments for up to 4 tabs; horizontal scroll for 5+ tabs
    // so narrow 360 dp screens never overflow.
    final useEqualWidth = tabs.length <= 4;

    Widget buildSegment(int i) {
      final isSelected = i == selectedIndex;
      return GestureDetector(
        onTap: () => onSelected(i),
        child: Container(
          height: AppTokens.minTouchTarget,
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? colors.primary : Colors.transparent,
            borderRadius: BorderRadius.circular(AppTokens.radiusPill),
          ),
          child: Text(
            tabs[i],
            maxLines: 1,
            softWrap: false,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelMedium?.copyWith(
              color: isSelected ? colors.onPrimary : colors.textSecondary,
            ),
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTokens.space4),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
      ),
      child: useEqualWidth
          ? Row(
              children: [
                for (int i = 0; i < tabs.length; i++) ...[
                  if (i > 0) const SizedBox(width: AppTokens.space4),
                  Expanded(child: buildSegment(i)),
                ],
              ],
            )
          : SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (int i = 0; i < tabs.length; i++) ...[
                    if (i > 0) const SizedBox(width: AppTokens.space4),
                    buildSegment(i),
                  ],
                ],
              ),
            ),
    );
  }
}
