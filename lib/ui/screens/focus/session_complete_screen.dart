import 'package:flutter/material.dart';
import 'package:task_stella/model/focus_session.dart';
import 'package:task_stella/service/focus_service.dart';
import 'package:task_stella/service/shop_service.dart';
import 'package:task_stella/service/wallet_service.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';
import 'package:task_stella/ui/widgets/mascot_view.dart';
import 'package:task_stella/ui/widgets/primary_button.dart';
import 'package:task_stella/ui/widgets/secondary_button.dart';
import 'package:task_stella/ui/widgets/theme_scene.dart';

/// Celebration & reward claim screen matching `Screens zin` (`07 Session Complete`).
///
/// Enforces one-time reward claiming via [FocusService.claimReward] and
/// displays the anti-farming (< 5 min = 0 coins) and early-finish (0.5/min) rules.
class SessionCompleteScreen extends StatefulWidget {
  const SessionCompleteScreen({
    super.key,
    required this.session,
    required this.focusService,
    required this.shopService,
    required this.walletService,
    this.targetTitle,
    this.onSelectTab,
  });

  final FocusSession session;
  final FocusService focusService;
  final ShopService shopService;
  final WalletService walletService;
  final String? targetTitle;
  final ValueChanged<int>? onSelectTab;

  @override
  State<SessionCompleteScreen> createState() => _SessionCompleteScreenState();
}

class _SessionCompleteScreenState extends State<SessionCompleteScreen> {
  late FocusSession _session;

  @override
  void initState() {
    super.initState();
    _session = widget.session;
  }

  int get _previewCoins {
    if (_session.isBreak) return 0;
    if (_session.actualSeconds < FocusService.minRewardSeconds) return 0;
    if (_session.actualSeconds >= _session.plannedSeconds) {
      return _session.actualSeconds ~/ 60;
    }
    return _session.actualSeconds ~/ 120;
  }

  bool get _isFullSession => _session.actualSeconds >= _session.plannedSeconds;

  String get _sessionTypeLabel {
    if (_session.isBreak) return 'Break';
    return _isFullSession ? 'Full focus' : 'Ended early';
  }

  String _equippedAvatarPath() {
    final avatarId = widget.shopService.inventory.equippedAvatarId;
    for (final item in widget.shopService.catalog) {
      if (item.id == avatarId) return item.assetPath;
    }
    return 'assets/mascots/Mascot.png';
  }

  String? _equippedThemePath() {
    final themeId = widget.shopService.inventory.equippedThemeId;
    for (final item in widget.shopService.catalog) {
      if (item.id == themeId) return item.assetPath;
    }
    return null;
  }

  void _claimCoins() {
    if (_session.isBreak || _session.isRewardClaimed) return;
    try {
      final claimed = widget.focusService.claimReward(sessionId: _session.id);
      setState(() {
        _session = claimed;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            claimed.coinsAwarded > 0
                ? 'Claimed +${claimed.coinsAwarded} Star Coins!'
                : 'Session recorded (under 5 min rule — 0 coins).',
          ),
        ),
      );
    } on Object catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not claim reward: $e')));
    }
  }

  void _goToTab(int tabIndex) {
    Navigator.pop(context);
    widget.onSelectTab?.call(tabIndex);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final displayCoins = _session.isRewardClaimed
        ? _session.coinsAwarded
        : _previewCoins;
    final focusedMinutes = _session.actualSeconds ~/ 60;
    final focusedSecs = _session.actualSeconds % 60;
    final formattedMinutes = focusedMinutes > 0
        ? '$focusedMinutes'
        : '${focusedSecs}s';

    final subtitle =
        widget.targetTitle != null && widget.targetTitle!.isNotEmpty
        ? '$focusedMinutes calm minutes on ${widget.targetTitle}. Keep growing!'
        : 'Focused for ${focusedMinutes}m ${focusedSecs.toString().padLeft(2, '0')}s.';

    final canClaim = !_session.isBreak && !_session.isRewardClaimed;

    return Scaffold(
      backgroundColor: colors.tintButter,
      body: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ThemeScene(
              themeAssetPath: _equippedThemePath(),
              height: 120,
              isNight: false,
            ),
          ),
          SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(
                AppTokens.screenPadding,
                AppTokens.space24,
                AppTokens.screenPadding,
                AppTokens.space24,
              ),
              child: Column(
                children: [
                  MascotView(
                    avatarAssetPath: _equippedAvatarPath(),
                    mood: MascotMood.cheering,
                    size: 96,
                  ),
                  const SizedBox(height: AppTokens.space16),
                  Text('Great focus', style: textTheme.headlineLarge),
                  const SizedBox(height: AppTokens.space8),
                  Text(
                    subtitle,
                    style: textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: AppTokens.space24),

                  // Hero reward card.
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppTokens.cardPadding),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(AppTokens.radiusHero),
                    ),
                    child: Column(
                      children: [
                        Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: colors.reward,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.star_rounded,
                            size: 28,
                            color: colors.onReward,
                          ),
                        ),
                        const SizedBox(height: AppTokens.space12),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            '+$displayCoins coins',
                            style: textTheme.displayLarge,
                          ),
                        ),
                        const SizedBox(height: AppTokens.space8),
                        Text(
                          _rewardSubtext(),
                          style: textTheme.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppTokens.space16),

                  // 3 stat mini-cards.
                  Row(
                    children: [
                      Expanded(
                        child: _StatCard(
                          icon: Icons.timer_outlined,
                          iconBg: colors.tintSage,
                          iconColor: colors.primary,
                          value: formattedMinutes,
                          label: focusedMinutes > 0 ? 'minutes' : 'focused',
                        ),
                      ),
                      const SizedBox(width: AppTokens.space12),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.local_fire_department_outlined,
                          iconBg: colors.tintButter,
                          iconColor: colors.warning,
                          value: _sessionTypeLabel,
                          label: 'session',
                        ),
                      ),
                      const SizedBox(width: AppTokens.space12),
                      Expanded(
                        child: _StatCard(
                          icon: Icons.check_circle_outline_rounded,
                          iconBg: colors.tintLavender,
                          iconColor: colors.accentOnTint,
                          value: widget.targetTitle != null ? '1' : '0',
                          label: 'task focused',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTokens.space24),

                  // Primary CTA: Claim Coins first -> Back to Home after claiming.
                  PrimaryButton(
                    label: canClaim
                        ? (displayCoins > 0
                              ? 'Claim +$displayCoins coins'
                              : 'Save session')
                        : 'Back to Home',
                    onPressed: canClaim ? _claimCoins : () => _goToTab(0),
                  ),
                  const SizedBox(height: AppTokens.space12),

                  // Secondary CTA: Spend coins -> Shop tab (index 3 in AppShell).
                  SecondaryButton(
                    label: 'Spend coins',
                    isWhite: true,
                    onPressed: () => _goToTab(3),
                  ),
                  const SizedBox(height: AppTokens.space8),

                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    style: TextButton.styleFrom(
                      foregroundColor: colors.primary,
                      minimumSize: const Size(
                        AppTokens.minTouchTarget,
                        AppTokens.minTouchTarget,
                      ),
                    ),
                    child: const Text('Another session'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _rewardSubtext() {
    if (_session.isBreak) {
      return 'Break sessions do not earn rewards';
    }
    if (_session.actualSeconds < FocusService.minRewardSeconds) {
      return '0 coins: under 5 min rule • Balance ${widget.walletService.balance}';
    }
    if (_session.isRewardClaimed) {
      return 'Claimed! New balance ${widget.walletService.balance}';
    }
    return 'Tap below to claim • Balance ${widget.walletService.balance}';
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.iconBg,
    required this.iconColor,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color iconBg;
  final Color iconColor;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(AppTokens.space12),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: Icon(icon, size: AppTokens.space18, color: iconColor),
          ),
          const SizedBox(height: AppTokens.space12),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(value, style: textTheme.titleMedium),
          ),
          const SizedBox(height: AppTokens.space4),
          Text(
            label,
            style: textTheme.labelSmall,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
