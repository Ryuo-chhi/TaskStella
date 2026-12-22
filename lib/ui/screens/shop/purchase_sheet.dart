import 'package:flutter/material.dart';
import 'package:task_stella/model/shop_item.dart';
import 'package:task_stella/model/shop_item_type.dart';
import 'package:task_stella/service/shop_service.dart';
import 'package:task_stella/service/wallet_service.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';
import 'package:task_stella/ui/widgets/coin_chip.dart';
import 'package:task_stella/ui/widgets/mascot_view.dart';
import 'package:task_stella/ui/widgets/primary_button.dart';
import 'package:task_stella/ui/widgets/secondary_button.dart';
import 'package:task_stella/ui/widgets/theme_scene.dart';

/// Modal bottom sheet handling item preview, ownership, purchase, and equip.
///
/// Enforces all three US-04 states:
/// 1. Owned / starter -> shows "Owned" and "Equip Now" (never double-charges).
/// 2. Unowned & affordable -> shows balance breakdown and "Confirm Purchase".
/// 3. Insufficient coins -> disables "Confirm Purchase" and shows missing coins.
class PurchaseSheet extends StatelessWidget {
  final ShopItem item;
  final ShopService shopService;
  final WalletService walletService;
  final VoidCallback? onThemeChanged;
  final ValueChanged<int>? onSelectTab;

  const PurchaseSheet({
    super.key,
    required this.item,
    required this.shopService,
    required this.walletService,
    this.onThemeChanged,
    this.onSelectTab,
  });

  /// Presents [PurchaseSheet] as a modal bottom sheet and returns `true` when
  /// a purchase or equip mutated state.
  static Future<bool?> show(
    BuildContext context, {
    required ShopItem item,
    required ShopService shopService,
    required WalletService walletService,
    VoidCallback? onThemeChanged,
    ValueChanged<int>? onSelectTab,
  }) {
    return showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => PurchaseSheet(
        item: item,
        shopService: shopService,
        walletService: walletService,
        onThemeChanged: onThemeChanged,
        onSelectTab: onSelectTab,
      ),
    );
  }

  bool get _isOwned => shopService.isOwned(itemId: item.id);

  bool get _isEquipped {
    final inventory = shopService.inventory;
    return switch (item.type) {
      ShopItemType.theme => inventory.equippedThemeId == item.id,
      ShopItemType.sound => inventory.equippedSoundId == item.id,
      ShopItemType.companionAvatar => inventory.equippedAvatarId == item.id,
    };
  }

  String get _categoryLabel => switch (item.type) {
    ShopItemType.sound => 'Sound',
    ShopItemType.theme => 'Background',
    ShopItemType.companionAvatar => 'Mascots',
  };

  void _handleEquip(BuildContext context) {
    try {
      shopService.equip(itemId: item.id);
      if (item.type == ShopItemType.theme) {
        onThemeChanged?.call();
      }
      Navigator.pop(context, true);
    } on Object catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar((SnackBar(content: Text('Could not equip item: $e'))));
    }
  }

  void _handlePurchase(BuildContext context) {
    try {
      shopService.purchase(itemId: item.id);
      Navigator.pop(context, true);
    } on Object catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Purchase failed: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final balance = walletService.balance;
    final canAffort = balance >= item.price;
    final missingCoins = item.price - balance;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppTokens.screenPadding,
          AppTokens.space12,
          AppTokens.screenPadding,
          AppTokens.space24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: AppTokens.space4,
              decoration: BoxDecoration(
                color: colors.divider,
                borderRadius: BorderRadius.circular(AppTokens.radiusPill),
              ),
            ),
            const SizedBox(height: AppTokens.space24),

            // Item Preview
            _buildPreview(colors),
            const SizedBox(height: AppTokens.space16),

            // Title + Category + Price/Owned
            Text(item.name, style: textTheme.titleMedium),
            const SizedBox(height: AppTokens.space8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(_categoryLabel, style: textTheme.bodySmall),
                const SizedBox(width: AppTokens.space8),
                Text('•', style: textTheme.bodySmall),
                const SizedBox(width: AppTokens.space8),
                if (_isOwned)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppTokens.space12,
                      vertical: AppTokens.space4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.tintSage,
                      borderRadius: BorderRadius.circular(AppTokens.radiusPill),
                    ),
                    child: Text(
                      _isEquipped ? 'Equipped' : 'Owned',
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.primary,
                      ),
                    ),
                  )
                else
                  CoinChip(amount: item.price, compact: true),
              ],
            ),
            const SizedBox(height: AppTokens.space8),

            // Balance breakdown or insufficient coins warning
            if (!_isOwned) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppTokens.space16),
                decoration: BoxDecoration(
                  color: canAffort ? colors.background : colors.tintPeach,
                  borderRadius: BorderRadius.circular(AppTokens.radiusInput),
                ),
                child: Column(
                  children: [
                    _BalanceRow(
                      label: 'Current balance',
                      value: '$balance coins',
                      valueColor: colors.primary,
                    ),
                    const SizedBox(height: AppTokens.space8),
                    if (canAffort)
                      _BalanceRow(
                        label: 'Balance after',
                        value: '${balance - item.price} coins',
                        valueColor: colors.primary,
                      )
                    else
                      Row(
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            size: AppTokens.space18,
                            color: colors.alert,
                          ),
                          const SizedBox(width: AppTokens.space8),
                          Expanded(
                            child: Text(
                              'Need $missingCoins more coins to unlock',
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.alert,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppTokens.space24),
            ],

            // Primary button CTA
            if (_isOwned)
              PrimaryButton(
                label: _isEquipped ? 'Equipped' : 'Equip Now',
                isEnabled: !_isEquipped,
                onPressed: () => _handleEquip(context),
              )
            else
              PrimaryButton(
                label: 'Confirm Purchase',
                isEnabled: canAffort,
                onPressed: () => _handlePurchase(context),
              ),
            const SizedBox(height: AppTokens.space24),

            // Secondary button actions
            if (!_isOwned && !canAffort && onSelectTab != null) ...[
              SecondaryButton(
                label: 'Earn Coins in Focus Session',
                onPressed: () {
                  Navigator.pop(context, false);
                  onSelectTab!(2);
                },
              ),
              const SizedBox(height: AppTokens.space8),
            ],
            SecondaryButton(
              label: 'Cancel',
              isWhite: true,
              onPressed: () {
                Navigator.pop(context, false);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreview(AppColors colors) {
    return switch (item.type) {
      ShopItemType.sound => Container(
        width: 120,
        height: 120,
        decoration: BoxDecoration(
          color: colors.tintLavender,
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        ),
        alignment: Alignment.center,
        child: Icon(Icons.waves_rounded, size: 48, color: colors.textPrimary),
      ),
      ShopItemType.companionAvatar => MascotView(
        avatarAssetPath: item.assetPath,
        mood: MascotMood.idle,
        size: 108,
      ),
      ShopItemType.theme => SizedBox(
        width: 180,
        child: ThemeScene(
          themeAssetPath: item.assetPath,
          height: 112,
          borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        ),
      ),
    };
  }
}

class _BalanceRow extends StatelessWidget {
  final String label;
  final String value;
  final Color valueColor;

  const _BalanceRow({
    required this.label,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: textTheme.bodySmall,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: AppTokens.space8),
        Text(value, style: textTheme.labelMedium?.copyWith(color: valueColor)),
      ],
    );
  }
}
