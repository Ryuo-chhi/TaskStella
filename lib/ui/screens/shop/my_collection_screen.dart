import 'package:flutter/material.dart';
import 'package:task_stella/model/shop_item.dart';
import 'package:task_stella/model/shop_item_type.dart';
import 'package:task_stella/service/shop_service.dart';
import 'package:task_stella/ui/theme/app_colors.dart';
import 'package:task_stella/ui/theme/app_tokens.dart';
import 'package:task_stella/ui/widgets/secondary_button.dart';
import 'package:task_stella/ui/widgets/segmented_tabs.dart';
import 'package:task_stella/ui/widgets/shop_item_card.dart';

class MyCollectionScreen extends StatefulWidget {
  final ShopService shopService;
  final VoidCallback? onThemeChanged;
  final ShopItemType initialType;

  const MyCollectionScreen({
    super.key,
    required this.shopService,
    this.onThemeChanged,
    this.initialType = ShopItemType.companionAvatar,
  });

  @override
  State<MyCollectionScreen> createState() => _MyCollectionScreenState();
}

class _MyCollectionScreenState extends State<MyCollectionScreen> {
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

  late ShopItemType _selectedType;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType;
  }

  bool _isEquipped(ShopItem item) {
    final inventory = widget.shopService.inventory;
    return switch (item.type) {
      ShopItemType.sound => inventory.equippedSoundId == item.id,
      ShopItemType.theme => inventory.equippedThemeId == item.id,
      ShopItemType.companionAvatar => inventory.equippedAvatarId == item.id,
    };
  }

  String _nameForId(String id) {
    for (final item in widget.shopService.catalog) {
      if (item.id == id) return item.name;
    }
    return 'Default';
  }

  void _equipItem(ShopItem item) {
    try {
      widget.shopService.equip(itemId: item.id);
      setState(() {});
      if (item.type == ShopItemType.theme) {
        widget.onThemeChanged?.call();
      }
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Equipped ${item.name}')));
    } on Object catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Could not equip item: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppColors.of(context);
    final textTheme = Theme.of(context).textTheme;
    final inventory = widget.shopService.inventory;

    final ownedItems = widget.shopService
        .itemsByType(type: _selectedType)
        .where((item) => widget.shopService.isOwned(itemId: item.id))
        .toList();

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTokens.screenPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: AppTokens.space12),

              // Hearder row
              Row(
                children: [
                  Material(
                    color: colors.surface,
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: () => Navigator.pop(context),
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
                  Expanded(
                    child: Center(
                      child: Text('My items', style: textTheme.titleMedium),
                    ),
                  ),
                  const SizedBox(width: AppTokens.minTouchTarget),
                ],
              ),
              const SizedBox(height: AppTokens.space24),

              // Reuse SegmenTabes widget
              SegmentedTabs(
                tabs: _tabLabels,
                selectedIndex: _tabs.indexOf(_selectedType),
                onSelected: (index) {
                  setState(() {
                    _selectedType = _tabs[index];
                  });
                },
              ),
              const SizedBox(height: AppTokens.space24),

              //   Owned items grid
              Expanded(
                child: ownedItems.isEmpty
                    ? Center(
                        child: Text(
                          'No owned items in this category yet.',
                          style: textTheme.bodyMedium?.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      )
                    : GridView.builder(
                        itemCount: ownedItems.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: AppTokens.space12,
                              mainAxisSpacing: AppTokens.space12,
                              childAspectRatio: 0.84
                            ),
                        itemBuilder: (context, index) {
                          final item = ownedItems[index];
                          return ShopItemCard(
                            item: item,
                            isOwned: true,
                            isEquipped: _isEquipped(item),
                            onTap: () => _equipItem(item),
                          );
                        },
                      ),
              ),
              const SizedBox(height: AppTokens.space16),

              //   Active loadout summary
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppTokens.space12),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(AppTokens.radiusInput),
                  border: Border.all(color: colors.divider),
                ),
                child: Text(
                  'Active : ${_nameForId(inventory.equippedAvatarId)} • '
                  '${_nameForId(inventory.equippedThemeId)} • '
                  '${_nameForId(inventory.equippedSoundId)}',
                  style: textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ),
              const SizedBox(height: AppTokens.space12),

              SecondaryButton(
                label: 'Get more in the shop',
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(height: AppTokens.space16),
            ],
          ),
        ),
      ),
    );
  }
}
