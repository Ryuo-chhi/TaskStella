import 'package:flutter/material.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';

/// Simple data object describing one regular tab in [BottomNavBar].
class _NavTabItem {
  const _NavTabItem({required this.label, required this.icon});

  final String label;
  final IconData icon;
}

/// Custom 5-tab bottom navigation bar for TaskStella.
///
/// Tabs:
/// - `0`: Home
/// - `1`: Planner
/// - `2`: Focus (elevated circular button in the center)
/// - `3`: Shop
/// - `4`: Profile
///
/// This widget does not store which tab is active. Instead, `AppShell` passes
/// [currentIndex] down and receives taps back through [onTabSelected].
class BottomNavBar extends StatelessWidget {
  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
  });

  final int currentIndex;
  final ValueChanged<int> onTabSelected;

  // Regular tabs shown on the left (0, 1) and right (3, 4) of the Focus button.
  static const List<_NavTabItem> _leftTabs = [
    _NavTabItem(label: 'Home', icon: Icons.home_outlined),
    _NavTabItem(label: 'Planner', icon: Icons.calendar_today_outlined),
  ];

  static const List<_NavTabItem> _rightTabs = [
    _NavTabItem(label: 'Shop', icon: Icons.shopping_bag_outlined),
    _NavTabItem(label: 'Profile', icon: Icons.person_outline),
  ];

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);

    // Use a Stack so the raised center Focus button sits inside this widget's
    // own box. That way, tapping the top half of the circle still works.
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        // White rounded bar starting below a transparent top space (24 dp)
        // so the Focus button can poke up above the bar edge.
        Positioned(
          left: 0,
          right: 0,
          top: AppTokens.space24,
          bottom: 0,
          child: Container(
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppTokens.radiusCard),
              ),
            ),
          ),
        ),
        // All 5 tab buttons sit in one Row aligned to the bottom so every
        // text label lines up on the same horizontal baseline.
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.only(bottom: AppTokens.space8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (int i = 0; i < _leftTabs.length; i++)
                  Expanded(
                    child: _StandardNavTab(
                      label: _leftTabs[i].label,
                      icon: _leftTabs[i].icon,
                      isSelected: currentIndex == i,
                      onTap: () => onTabSelected(i),
                    ),
                  ),
                Expanded(
                  child: _FocusNavTab(
                    isSelected: currentIndex == 2,
                    onTap: () => onTabSelected(2),
                  ),
                ),
                for (int i = 0; i < _rightTabs.length; i++)
                  Expanded(
                    child: _StandardNavTab(
                      label: _rightTabs[i].label,
                      icon: _rightTabs[i].icon,
                      isSelected: currentIndex == i + 3,
                      onTap: () => onTabSelected(i + 3),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// A regular tab with an icon inside a soft active pill and a label below it.
class _StandardNavTab extends StatelessWidget {
  const _StandardNavTab({
    required this.label,
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final itemColor = isSelected ? colors.primary : colors.textSecondary;

    return GestureDetector(
      onTap: onTap,
      // Transparent background makes the whole tab area tappable.
      child: Container(
        color: Colors.transparent,
        // Extra top padding leaves space for the empty area above the white bar
        // so the icon sits centered inside the bar.
        padding: const EdgeInsets.only(
          top: AppTokens.space24 + AppTokens.space12,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Fixed pill size keeps icons from jumping when selected.
            Container(
              width: AppTokens.space32 + AppTokens.space24,
              height: AppTokens.space32,
              decoration: BoxDecoration(
                color: isSelected ? colors.tintSage : Colors.transparent,
                borderRadius: BorderRadius.circular(AppTokens.radiusPill),
              ),
              child: Icon(icon, size: AppTokens.space24, color: itemColor),
            ),
            const SizedBox(height: AppTokens.space4),
            Text(
              label,
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelSmall?.copyWith(color: itemColor),
            ),
          ],
        ),
      ),
    );
  }
}

/// The raised circular Focus button in the middle of [BottomNavBar].
class _FocusNavTab extends StatelessWidget {
  const _FocusNavTab({required this.isSelected, required this.onTap});

  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final labelColor = isSelected ? colors.primary : colors.textSecondary;

    return GestureDetector(
      onTap: onTap,
      // Transparent background makes the whole tab area tappable.
      child: Container(
        color: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: AppTokens.space32 + AppTokens.space24 + AppTokens.space4,
              height: AppTokens.space32 + AppTokens.space24 + AppTokens.space4,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isSelected ? colors.primaryPressed : colors.primary,
              ),
              child: Icon(
                Icons.timer_outlined,
                size: AppTokens.space24 + AppTokens.space4,
                color: colors.onPrimary,
              ),
            ),
            const SizedBox(height: AppTokens.space8),
            Text(
              'Focus',
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.ellipsis,
              style: textTheme.labelSmall?.copyWith(color: labelColor),
            ),
          ],
        ),
      ),
    );
  }
}
