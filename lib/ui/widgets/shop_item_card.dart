import 'package:flutter/material.dart';
import 'package:task_stella/model/shop_item.dart';
import 'package:task_stella/model/shop_item_type.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';
import 'package:task_stella/ui/widgets/coin_chip.dart';
import 'package:task_stella/ui/widgets/mascot_view.dart';
import 'package:task_stella/ui/widgets/theme_scene.dart';

/// Card representing one catalog item in `ShopScreen` and `MyCollectionScreen`.
///
/// Renders a category-appropriate preview (sound waves, layered hills theme
/// scene, or Chibi avatar) along with `Equipped`, `Owned`, or price badge.
class ShopItemCard extends StatelessWidget {
  final ShopItem item;
  final bool isOwned;
  final bool isEquipped;
  final bool isLocked;
  final VoidCallback onTap;

  const ShopItemCard({
    super.key,
    required this.item,
    required this.isOwned,
    required this.isEquipped,
    required this.onTap,
    this.isLocked = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;

    return Material(
      color: colors.surface,
      borderRadius: BorderRadius.circular(AppTokens.radiusCard),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppTokens.radiusCard),
        child: Container(
          padding: const EdgeInsets.all(AppTokens.space12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppTokens.radiusCard),
            border: Border.all(
              color: isEquipped ? colors.primary : colors.divider,
              width: isEquipped ? 1.5 : 1.0,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: _buildPreview(colors)),
              const SizedBox(height: AppTokens.space12),
              Text(
                item.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleSmall,
              ),
              const SizedBox(height: AppTokens.space8),
              _buildStatusBadge(colors, textTheme),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPreview(AppColors colors) {
    final previewRadius = BorderRadius.circular(AppTokens.radiusInput);

    return switch (item.type) {
      ShopItemType.sound => Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: colors.tintLavender,
          borderRadius: previewRadius,
        ),
        alignment: Alignment.center,
        child: Icon(Icons.waves_rounded, size: 36, color: colors.textPrimary),
      ),
      ShopItemType.theme => ThemeScene(
        themeAssetPath: item.assetPath,
        height: double.infinity,
        borderRadius: previewRadius,
      ),
      ShopItemType.companionAvatar => Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: colors.tintSage,
          borderRadius: previewRadius,
        ),
        alignment: Alignment.center,
        child: MascotView(
          avatarAssetPath: item.assetPath,
          size: 72,
        ),
      ),
    };
  }

  Widget _buildStatusBadge(AppColors colors, TextTheme textTheme) {
    if (isEquipped) {
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space12,
          vertical: AppTokens.space4,
        ),
        decoration: BoxDecoration(
          color: colors.primary,
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_rounded, size: 14, color: colors.onPrimary),
            const SizedBox(width: AppTokens.space4),
            Text(
              'Equipped',
              style: textTheme.labelSmall?.copyWith(color: colors.onPrimary),
            ),
          ],
        ),
      );
    }

    if (isOwned) {
      return Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.space12,
          vertical: AppTokens.space4,
        ),
        decoration: BoxDecoration(
          color: colors.tintSage,
          borderRadius: BorderRadius.circular(AppTokens.radiusPill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check_rounded, size: 14, color: colors.primary),
            const SizedBox(width: AppTokens.space4),
            Text(
              'Owned',
              style: textTheme.labelSmall?.copyWith(color: colors.primary),
            ),
          ],
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (isLocked) ...[
          Icon(
            Icons.lock_outline_rounded,
            size: AppTokens.space16,
            color: colors.textSecondary,
          ),
          const SizedBox(width: AppTokens.space4),
        ],
        CoinChip(amount: item.price, compact: true),
      ],
    );
  }
}