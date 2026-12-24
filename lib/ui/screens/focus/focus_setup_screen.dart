import 'package:flutter/material.dart';
import 'package:task_stella/model/plan_item.dart';
import 'package:task_stella/model/shop_item_type.dart';
import 'package:task_stella/service/assignment_service.dart';
import 'package:task_stella/service/focus_service.dart';
import 'package:task_stella/service/shop_service.dart';
import 'package:task_stella/service/task_service.dart';
import 'package:task_stella/service/wallet_service.dart';
import 'package:task_stella/ui/screens/focus/focus_timer_screen.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';
import 'package:task_stella/ui/widgets/primary_button.dart';
import 'package:task_stella/ui/widgets/priority_pill.dart';
import 'package:task_stella/ui/widgets/sound_chip.dart';
import 'package:task_stella/ui/widgets/theme_scene.dart';

/// Focus configuration screen matching `Screens zin` (`06 Focus Setup`).
///
/// Lets the student optionally link a [PlanItem] (`Task` or `Assignment`),
/// pick a duration (disabling Start if `<= 0`), and choose an owned ambient
/// sound (prompting Shop unlock when tapping a locked sound).
class FocusSetupScreen extends StatefulWidget {
  final FocusService focusService;
  final ShopService shopService;
  final WalletService walletService;
  final TaskService taskService;
  final AssignmentService assignmentService;
  final ValueChanged<int>? onSelectTab;
  final bool showCloseButton;
  
  const FocusSetupScreen({
    super.key,
    required this.focusService,
    required this.shopService,
    required this.walletService,
    required this.taskService,
    required this.assignmentService,
    this.onSelectTab,
    this.showCloseButton = false,
  });


  @override
  State<FocusSetupScreen> createState() => _FocusSetupScreenState();
}

class _FocusSetupScreenState extends State<FocusSetupScreen> {
  static const List<int> _presetMinutes = <int>[15, 25, 45, 60];

  int _durationMinutes = 25;
  String? _selectedPlanItemId;
  String? _selectedSoundId;

  @override
  void initState() {
    super.initState();
    final equippedSound = widget.shopService.inventory.equippedSoundId;
    if (equippedSound.isNotEmpty &&
        widget.shopService.isOwned(itemId: equippedSound)) {
      _selectedSoundId = equippedSound;
    } else {
      final sounds = widget.shopService.itemsByType(type: ShopItemType.sound);
      for (final sound in sounds) {
        if (widget.shopService.isOwned(itemId: sound.id)) {
          _selectedSoundId = sound.id;
          break;
        }
      }
    }
  }

  List<PlanItem> get _availablePlanItems {
    return <PlanItem>[
      ...widget.taskService.tasks.where((t) => !t.isCompleted),
      ...widget.assignmentService.assignments.where((a) => !a.isCompleted),
    ];
  }

  PlanItem? get _selectedPlanItem {
    if (_selectedPlanItemId == null) return null;
    for (final item in _availablePlanItems) {
      if (item.id == _selectedPlanItemId) return item;
    }
    return null;
  }

  String? _selectedSoundName() {
    if (_selectedSoundId == null) return null;
    for (final item in widget.shopService.catalog) {
      if (item.id == _selectedSoundId) return item.name;
    }
    return null;
  }

  String? _equippedThemePath() {
    final themeId = widget.shopService.inventory.equippedThemeId;
    for (final item in widget.shopService.catalog) {
      if (item.id == themeId) return item.assetPath;
    }
    return null;
  }

  Future<void> _pickPlanItem() async {
    final items = _availablePlanItems;
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppTokens.screenPadding),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Focus on', style: textTheme.titleMedium),
                const SizedBox(height: AppTokens.space12),
                ListTile(
                  leading: Icon(
                    Icons.auto_stories_outlined,
                    color: colors.primary,
                  ),
                  title: const Text('General study (No linked item)'),
                  selected: _selectedPlanItemId == null,
                  onTap: () {
                    setState(() => _selectedPlanItemId = null);
                    Navigator.pop(sheetContext);
                  },
                ),
                if (items.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppTokens.space12,
                    ),
                    child: Text(
                      'No active tasks or assignments yet.',
                      style: textTheme.bodySmall,
                    ),
                  )
                else
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: items.length,
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return ListTile(
                          leading: Icon(
                            Icons.radio_button_unchecked_rounded,
                            color: colors.primary,
                          ),
                          title: Text(item.title),
                          subtitle: Text(item.priority.name.toUpperCase()),
                          selected: _selectedPlanItemId == item.id,
                          onTap: () {
                            setState(() => _selectedPlanItemId = item.id);
                            Navigator.pop(sheetContext);
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickCustomDuration() async {
    final controller = TextEditingController(
      text: _durationMinutes > 0 ? '$_durationMinutes' : '',
    );

    final result = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Custom duration'),
          content: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            autofocus: true,
            decoration: const InputDecoration(
              labelText: 'Minutes',
              hintText: 'e.g. 30',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                final parsed = int.tryParse(controller.text.trim()) ?? 0;
                Navigator.pop(dialogContext, parsed);
              },
              child: const Text('Apply'),
            ),
          ],
        );
      },
    );

    controller.dispose();
    if (result != null && mounted) {
      setState(() {
        _durationMinutes = result;
      });
    }
  }

  Future<void> _showLockedSoundPrompt(String soundName, int price) async {
    final colors = AppColors.of(context);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('$soundName is locked'),
          content: Text(
            'Unlock $soundName in the Reward Shop for $price Star Coins to use '
            'it during focus sessions.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Dismiss'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                // Shop is tab index 3 in AppShell.
                widget.onSelectTab?.call(3);
              },
              style: FilledButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
              ),
              child: const Text('Go to Shop'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _startFocusSession() async {
    if (_durationMinutes <= 0) return;
    try {
      final session = widget.focusService.startSession(
        plannedMinutes: _durationMinutes,
        targetPlanItemId: _selectedPlanItemId,
        soundId: _selectedSoundId,
      );
      if (!mounted) return;
      await Navigator.push<void>(
        context,
        MaterialPageRoute<void>(
          builder: (_) => FocusTimerScreen(
            session: session,
            focusService: widget.focusService,
            shopService: widget.shopService,
            walletService: widget.walletService,
            targetTitle: _selectedPlanItem?.title,
            soundName: _selectedSoundName(),
            onSelectTab: widget.onSelectTab,
          ),
        ),
      );
      if (mounted) {
        setState(() {});
      }
    } on Object catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Could not start session: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final selectedTarget = _selectedPlanItem;
    final sounds = widget.shopService.itemsByType(type: ShopItemType.sound);
    final isValidDuration = _durationMinutes > 0;

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top ThemeScene banner matching 06 Focus Setup.
            ThemeScene(
              themeAssetPath: _equippedThemePath(),
              height: 156,
              isNight: true,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppTokens.screenPadding,
                    vertical: AppTokens.space12,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (widget.showCloseButton)
                        Material(
                          color: colors.surface,
                          shape: const CircleBorder(),
                          child: InkWell(
                            onTap: () => Navigator.maybePop(context),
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
                        )
                      else
                        const SizedBox(width: AppTokens.minTouchTarget),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(
                            top: AppTokens.space12,
                          ),
                          child: Text(
                            'Focus time',
                            style: textTheme.titleMedium,
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                      const SizedBox(width: AppTokens.minTouchTarget),
                    ],
                  ),
                ),
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(AppTokens.screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Focusing on section.
                  Text('Focusing on', style: textTheme.bodySmall),
                  const SizedBox(height: AppTokens.space8),
                  Material(
                    color: colors.surface,
                    borderRadius: BorderRadius.circular(AppTokens.radiusCard),
                    child: InkWell(
                      onTap: _pickPlanItem,
                      borderRadius: BorderRadius.circular(AppTokens.radiusCard),
                      child: Padding(
                        padding: const EdgeInsets.all(AppTokens.space16),
                        child: Row(
                          children: [
                            Icon(
                              Icons.radio_button_unchecked_rounded,
                              color: colors.textSecondary,
                            ),
                            const SizedBox(width: AppTokens.space12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    selectedTarget?.title ??
                                        'General study session',
                                    style: textTheme.titleSmall,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: AppTokens.space4),
                                  Text(
                                    selectedTarget == null
                                        ? 'Tap to link a task or assignment'
                                        : 'Tap to change target item',
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            if (selectedTarget != null) ...[
                              const SizedBox(width: AppTokens.space8),
                              PriorityPill(
                                priority: selectedTarget.priority,
                                tinted: true,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppTokens.space12),

                  // Potential reward preview row.
                  Row(
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: colors.reward,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: colors.onReward,
                        ),
                      ),
                      const SizedBox(width: AppTokens.space8),
                      Expanded(
                        child: Text(
                          isValidDuration
                              ? 'Earn $_durationMinutes coins for a full session'
                              : 'Duration must be greater than 0',
                          style: textTheme.bodySmall?.copyWith(
                            color: isValidDuration
                                ? colors.textSecondary
                                : colors.alert,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTokens.space24),

                  // Duration card.
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppTokens.cardPadding),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(AppTokens.radiusCard),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Duration', style: textTheme.bodySmall),
                        const SizedBox(height: AppTokens.space8),
                        Text(
                          '$_durationMinutes min',
                          style: textTheme.displayLarge?.copyWith(
                            color: isValidDuration
                                ? colors.textPrimary
                                : colors.alert,
                          ),
                        ),
                        const SizedBox(height: AppTokens.space16),
                        Wrap(
                          spacing: AppTokens.space8,
                          runSpacing: AppTokens.space8,
                          children: [
                            for (final minutes in _presetMinutes)
                              _DurationChip(
                                label: '$minutes min',
                                isSelected: _durationMinutes == minutes,
                                onTap: () => setState(
                                  () => _durationMinutes = minutes,
                                ),
                              ),
                            _DurationChip(
                              label: 'Custom',
                              isSelected: !_presetMinutes.contains(
                                _durationMinutes,
                              ),
                              onTap: _pickCustomDuration,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppTokens.space24),

                  // Ambient sound chips.
                  Text('Ambient sound', style: textTheme.bodySmall),
                  const SizedBox(height: AppTokens.space12),
                  Wrap(
                    spacing: AppTokens.space8,
                    runSpacing: AppTokens.space8,
                    children: [
                      SoundChip(
                        label: 'None',
                        icon: Icons.volume_off_outlined,
                        isSelected: _selectedSoundId == null,
                        onTap: () => setState(() => _selectedSoundId = null),
                      ),
                      for (final sound in sounds)
                        Builder(
                          builder: (context) {
                            final owned = widget.shopService.isOwned(
                              itemId: sound.id,
                            );
                            return SoundChip(
                              label: sound.name,
                              isSelected: _selectedSoundId == sound.id,
                              isLocked: !owned,
                              price: sound.price,
                              onTap: () {
                                if (owned) {
                                  setState(() => _selectedSoundId = sound.id);
                                } else {
                                  _showLockedSoundPrompt(
                                    sound.name,
                                    sound.price,
                                  );
                                }
                              },
                            );
                          },
                        ),
                    ],
                  ),
                  const SizedBox(height: AppTokens.space24),

                  // Anti-farming notice banner.
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppTokens.space16),
                    decoration: BoxDecoration(
                      color: colors.tintButter,
                      borderRadius: BorderRadius.circular(
                        AppTokens.radiusInput,
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.info_outline_rounded,
                          size: 20,
                          color: colors.textPrimary,
                        ),
                        const SizedBox(width: AppTokens.space12),
                        Expanded(
                          child: Text(
                            'Stay on this screen to earn full coins.',
                            style: textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppTokens.space24),

                  // Primary Start Focus CTA.
                  PrimaryButton(
                    label: 'Start focus',
                    isEnabled: isValidDuration,
                    onPressed: _startFocusSession,
                  ),
                  const SizedBox(height: AppTokens.space24),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DurationChip extends StatelessWidget {
  const _DurationChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: isSelected ? colors.primary : colors.background,
      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            minHeight: AppTokens.minTouchTarget,
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppTokens.space16,
              vertical: AppTokens.space8,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isSelected) ...[
                  Icon(
                    Icons.check_rounded,
                    size: AppTokens.space16,
                    color: colors.onPrimary,
                  ),
                  const SizedBox(width: AppTokens.space4),
                ],
                Text(
                  label,
                  style: textTheme.labelMedium?.copyWith(
                    color: isSelected ? colors.onPrimary : colors.textPrimary,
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
