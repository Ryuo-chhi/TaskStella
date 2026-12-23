import 'dart:async';

import 'package:flutter/material.dart';
import 'package:task_stella/model/focus_session.dart';
import 'package:task_stella/model/session_status.dart';
import 'package:task_stella/service/focus_service.dart';
import 'package:task_stella/service/shop_service.dart';
import 'package:task_stella/service/wallet_service.dart';
import 'package:task_stella/ui/screens/focus/session_complete_screen.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';
import 'package:task_stella/ui/widgets/mascot_view.dart';
import 'package:task_stella/ui/widgets/primary_button.dart';
import 'package:task_stella/ui/widgets/progress_ring.dart';
import 'package:task_stella/ui/widgets/secondary_button.dart';
import 'package:task_stella/ui/widgets/sound_chip.dart';
import 'package:task_stella/ui/widgets/theme_scene.dart';

/// Active Pomodoro countdown screen matching `Screens zin`
/// (`07 Focus Timer / Running` and `07 Focus Timer / Cancel dialog`).
///
/// Owns [Timer.periodic] (cancelled safely in [dispose]) and guards system back
/// navigation with [PopScope] so active sessions are never left unended.
class FocusTimerScreen extends StatefulWidget {
  const FocusTimerScreen({
    super.key,
    required this.session,
    required this.focusService,
    required this.shopService,
    required this.walletService,
    this.targetTitle,
    this.soundName,
    this.onSelectTab,
  });

  final FocusSession session;
  final FocusService focusService;
  final ShopService shopService;
  final WalletService walletService;
  final String? targetTitle;
  final String? soundName;
  final ValueChanged<int>? onSelectTab;

  @override
  State<FocusTimerScreen> createState() => _FocusTimerScreenState();
}

class _FocusTimerScreenState extends State<FocusTimerScreen> {
  late FocusSession _session;
  Timer? _timer;
  int _elapsedSeconds = 0;
  bool _isSoundMuted = false;

  bool get _isPaused => _session.status == SessionStatus.paused;

  @override
  void initState() {
    super.initState();
    _session = widget.session;
    _startTicker();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTicker() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || _isPaused || _session.isEnded) return;
      final nextElapsed = _elapsedSeconds + 1;
      if (nextElapsed >= _session.plannedSeconds) {
        _completeAndNavigate(_session.plannedSeconds);
      } else {
        setState(() {
          _elapsedSeconds = nextElapsed;
        });
      }
    });
  }

  String _formatClock(int seconds) {
    final safe = seconds < 0 ? 0 : seconds;
    final minutes = (safe ~/ 60).toString().padLeft(2, '0');
    final secs = (safe % 60).toString().padLeft(2, '0');
    return '$minutes:$secs';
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

  void _togglePauseResume() {
    try {
      final updated = _isPaused
          ? widget.focusService.resume(sessionId: _session.id)
          : widget.focusService.pause(sessionId: _session.id);
      setState(() {
        _session = updated;
      });
    } on Object catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not update session: $e')));
    }
  }

  void _completeAndNavigate(int actualSeconds) {
    _timer?.cancel();
    try {
      final completed = widget.focusService.completeSession(
        sessionId: _session.id,
        actualSeconds: actualSeconds,
      );
      if (!mounted) return;
      Navigator.pushReplacement<void, void>(
        context,
        MaterialPageRoute<void>(
          builder: (_) => SessionCompleteScreen(
            session: completed,
            focusService: widget.focusService,
            shopService: widget.shopService,
            walletService: widget.walletService,
            targetTitle: widget.targetTitle,
            onSelectTab: widget.onSelectTab,
          ),
        ),
      );
    } on Object catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not finish session: $e')));
    }
  }

  Future<void> _confirmCancelSession() async {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    final shouldCancel = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Cancel now?'),
          content: const Text(
            "If you quit now, you won't claim the full reward.",
          ),
          actionsPadding: const EdgeInsets.fromLTRB(
            AppTokens.space24,
            0,
            AppTokens.space24,
            AppTokens.space24,
          ),
          actions: [
            PrimaryButton(
              label: 'Keep focusing',
              onPressed: () => Navigator.pop(dialogContext, false),
            ),
            const SizedBox(height: AppTokens.space8),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: () => Navigator.pop(dialogContext, true),
                icon: Icon(
                  Icons.delete_outline_rounded,
                  size: AppTokens.space18,
                  color: colors.alert,
                ),
                label: Text(
                  'Cancel session',
                  style: textTheme.labelLarge?.copyWith(color: colors.alert),
                ),
                style: TextButton.styleFrom(
                  minimumSize: const Size.fromHeight(AppTokens.minTouchTarget),
                ),
              ),
            ),
          ],
        );
      },
    );

    if (shouldCancel != true || !mounted) return;

    _timer?.cancel();
    try {
      widget.focusService.cancelSession(
        sessionId: _session.id,
        actualSeconds: _elapsedSeconds,
      );
      if (mounted) {
        Navigator.pop(context);
      }
    } on Object catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Could not cancel session: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final remainingSeconds = _session.plannedSeconds - _elapsedSeconds;
    final progress = _session.plannedSeconds > 0
        ? _elapsedSeconds / _session.plannedSeconds
        : 0.0;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) {
          _confirmCancelSession();
        }
      },
      child: Scaffold(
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
                padding: const EdgeInsets.symmetric(
                  horizontal: AppTokens.screenPadding,
                ),
                child: Column(
                  children: [
                    const SizedBox(height: AppTokens.space12),

                    // Top bar: Status pill | SoundChip | Close button.
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppTokens.space12,
                            vertical: AppTokens.space8,
                          ),
                          decoration: BoxDecoration(
                            color: _isPaused
                                ? colors.tintButter
                                : colors.tintSage,
                            borderRadius: BorderRadius.circular(
                              AppTokens.radiusPill,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _isPaused
                                    ? Icons.pause_rounded
                                    : Icons.play_arrow_rounded,
                                size: AppTokens.space16,
                                color: _isPaused
                                    ? colors.warning
                                    : colors.primary,
                              ),
                              const SizedBox(width: AppTokens.space4),
                              Text(
                                _isPaused ? 'Paused' : 'Active',
                                style: textTheme.labelSmall?.copyWith(
                                  color: _isPaused
                                      ? colors.warning
                                      : colors.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        if (widget.soundName != null &&
                            widget.soundName!.isNotEmpty) ...[
                          SoundChip(
                            label: _isSoundMuted
                                ? '${widget.soundName!} (Muted)'
                                : widget.soundName!,
                            isSelected: !_isSoundMuted,
                            icon: _isSoundMuted
                                ? Icons.volume_off_rounded
                                : Icons.water_drop_outlined,
                            onTap: () {
                              setState(() => _isSoundMuted = !_isSoundMuted);
                            },
                          ),
                          const SizedBox(width: AppTokens.space8),
                        ],
                        Material(
                          color: colors.surface,
                          shape: const CircleBorder(),
                          child: InkWell(
                            onTap: _confirmCancelSession,
                            customBorder: const CircleBorder(),
                            child: SizedBox(
                              width: AppTokens.minTouchTarget,
                              height: AppTokens.minTouchTarget,
                              child: Icon(
                                Icons.close_rounded,
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTokens.space24),

                    // Target task / assignment title.
                    Text(
                      widget.targetTitle ?? 'General study session',
                      style: textTheme.titleMedium,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: AppTokens.space24),

                    // Countdown ProgressRing.
                    ProgressRing(
                      progress: progress,
                      timeLabel: _formatClock(remainingSeconds),
                      subLabel: _isPaused ? 'paused' : 'remaining',
                    ),
                    const SizedBox(height: AppTokens.space24),

                    // Companion mascot.
                    MascotView(
                      avatarAssetPath: _equippedAvatarPath(),
                      mood: _isPaused
                          ? MascotMood.sleeping
                          : MascotMood.studying,
                      size: 92,
                      showMoodLabel: true,
                    ),
                    const SizedBox(height: AppTokens.space24),

                    // Circular Pause / Resume button.
                    Material(
                      color: colors.primary,
                      shape: const CircleBorder(),
                      child: InkWell(
                        onTap: _togglePauseResume,
                        customBorder: const CircleBorder(),
                        child: SizedBox(
                          width: 64,
                          height: 64,
                          child: Icon(
                            _isPaused
                                ? Icons.play_arrow_rounded
                                : Icons.pause_rounded,
                            size: 32,
                            color: colors.onPrimary,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTokens.space16),

                    // Finish early button (disabled while elapsed < 1s).
                    SecondaryButton(
                      label: 'Finish early',
                      isWhite: true,
                      isEnabled: _elapsedSeconds >= 1,
                      onPressed: () => _completeAndNavigate(_elapsedSeconds),
                    ),
                    const SizedBox(height: AppTokens.space8),

                    // Cancel session destructive text button.
                    TextButton.icon(
                      onPressed: _confirmCancelSession,
                      icon: Icon(
                        Icons.delete_outline_rounded,
                        size: AppTokens.space18,
                        color: colors.alert,
                      ),
                      label: Text(
                        'Cancel session',
                        style: textTheme.labelLarge?.copyWith(
                          color: colors.alert,
                        ),
                      ),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(
                          AppTokens.minTouchTarget,
                          AppTokens.minTouchTarget,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppTokens.space16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
