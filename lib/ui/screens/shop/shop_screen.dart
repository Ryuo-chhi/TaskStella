import 'package:flutter/material.dart';
import 'package:task_stella/model/shop_item.dart';
import 'package:task_stella/model/shop_item_type.dart';
import 'package:task_stella/service/shop_service.dart';
import 'package:task_stella/service/wallet_service.dart';
import 'package:task_stella/ui/screens/shop/my_collection_screen.dart';
import 'package:task_stella/ui/screens/shop/purchase_sheet.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';
import 'package:task_stella/ui/widgets/coin_chip.dart';
import 'package:task_stella/ui/widgets/mascot_view.dart';
import 'package:task_stella/ui/widgets/primary_button.dart';
import 'package:task_stella/ui/widgets/segmented_tabs.dart';
import 'package:task_stella/ui/widgets/shop_item_card.dart';

class ShopScreen extends StatefulWidget {
  final ShopService shopService;
  final WalletService walletService;
  final VoidCallback? onThemeChanged;
  final ValueChanged<int>? onSelectTab;

  const ShopScreen({
    super.key,
    required this.shopService,
    required this.walletService,
    this.onThemeChanged,
    this.onSelectTab,
  });

  @override
  State<ShopScreen> createState() => _ShopScreenState();
}

class _ShopScreenState extends State<ShopScreen> {
  static const List<ShopItemType> _tabs = <ShopItemType>[
    ShopItemType.companionAvatar,
    ShopItemType.theme,
    ShopItemType.sound,
  ];

  static const List<String> _tabLabels = <String>[
    'Mascots',
    'Themes',
    'Sounds',
  ];

  ShopItemType _selectedType = ShopItemType.companionAvatar;

  String _equippedAvatarPath() {
    final avatarId = widget.shopService.inventory.equippedAvatarId;
    for (final item in widget.shopService.catalog) {
      if (item.id == avatarId) return item.assetPath;
    }
    return 'assets/mascots/Mascot.png';
  }

  ShopItem? _featuredItem() {
    final items = widget.shopService.itemsByType(type: _selectedType);
    for (final item in items) {
      if (!widget.shopService.isOwned(itemId: item.id)) return item;
    }
    return items.isNotEmpty ? items.first : null;
  }

  Future<void> _openPurchaseSheet(ShopItem item) async {
    final changed = await PurchaseSheet.show(
      context,
      item: item,
      shopService: widget.shopService,
      walletService: widget.walletService,
      onThemeChanged: widget.onThemeChanged,
      onSelectTab: widget.onSelectTab,
    );
    if (changed == true && mounted) {
      setState(() {});
    }
  }

  Future<void> _openCollection() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute<void>(
        builder: (_) => MyCollectionScreen(
          shopService: widget.shopService,
          onThemeChanged: widget.onThemeChanged,
          initialType: _selectedType,
        ),
      ),
    );
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final items = widget.shopService.itemsByType(type: _selectedType);
    final balance = widget.walletService.balance;
    final featured = _featuredItem();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppTokens.screenPadding,
            AppTokens.space16,
            AppTokens.screenPadding,
            AppTokens.space32,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Shop | CoinChip | My Items
              Row(
                children: [
                  Expanded(child: Text('Shop', style: textTheme.headlineLarge)),
                  CoinChip(amount: balance),
                  const SizedBox(width: AppTokens.space8),
                  TextButton(
                    onPressed: _openCollection,
                    style: TextButton.styleFrom(
                      foregroundColor: colors.primary,
                      minimumSize: const Size(
                        AppTokens.minTouchTarget,
                        AppTokens.minTouchTarget,
                      ),
                      textStyle: textTheme.labelMedium,
                    ),
                    child: const Text('My Items'),
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.space16),

              // Category segmented tabs
              SegmentedTabs(
                tabs: _tabLabels,
                selectedIndex: _tabs.indexOf(_selectedType),
                onSelected: (index) {
                  setState(() => _selectedType = _tabs[index]);
                },
              ),
              const SizedBox(height: AppTokens.space24),

              // Featured item banner
              if (featured != null) ...[
                Container(
                  padding: const EdgeInsets.all(AppTokens.cardPadding),
                  decoration: BoxDecoration(
                    color: colors.tintLavender,
                    borderRadius: BorderRadius.circular(AppTokens.radiusCard),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Featured: ${featured.name}',
                              style: textTheme.titleMedium,
                            ),
                            const SizedBox(height: AppTokens.space4),
                            Text(
                              'Unlock rewards with your Star Coins',
                              style: textTheme.bodySmall,
                            ),
                            const SizedBox(height: AppTokens.space16),
                            PrimaryButton(
                              label: 'Preview',
                              isFullWidth: false,
                              isCompact: true,
                              onPressed: () => _openPurchaseSheet(featured),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: AppTokens.space12),
                      MascotView(
                        avatarAssetPath: _equippedAvatarPath(),
                        size: 80,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppTokens.space24),
              ],

              // 2-column shop grid
              if (items.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: AppTokens.space32,
                    ),
                    child: Text(
                      'No items available in this category yet.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                )
              else
                GridView.builder(
                  itemCount: items.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: AppTokens.space12,
                    mainAxisSpacing: AppTokens.space12,
                    childAspectRatio: 0.84,
                  ),
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final owned = widget.shopService.isOwned(itemId: item.id);
                    final equipped = widget.shopService.isEquipped(
                      itemId: item.id,
                    );
                    final locked = !owned && balance < item.price;

                    return ShopItemCard(
                      item: item,
                      isOwned: owned,
                      isEquipped: equipped,
                      isLocked: locked,
                      onTap: () => _openPurchaseSheet(item),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}
