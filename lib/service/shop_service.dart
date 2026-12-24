import 'package:task_stella/model/inventory.dart';
import 'package:task_stella/model/shop_item.dart';
import 'package:task_stella/model/shop_item_type.dart';
import 'package:task_stella/service/wallet_service.dart';

class ShopService {
  final WalletService _walletService;
  final List<ShopItem> _catalog;
  Inventory _inventory;

  ShopService({
    required WalletService walletService,
    required List<ShopItem> catalog,
    Inventory? initialInventory,
  // ignore: prefer_initializing_formals
  }) : _walletService = walletService,
       _catalog = List.unmodifiable(catalog),
       _inventory = initialInventory ?? Inventory();

  Inventory get inventory => _inventory;

  List<ShopItem> get catalog => _catalog;

  List<ShopItem> itemsByType({required ShopItemType type}) {
    return List.unmodifiable(_catalog.where((item) => item.type == type));
  }

  bool isOwned({required String itemId}) {
    final item = _findItemOrNull(itemId: itemId);
    if (item == null) return false;
    return item.isStarter || _inventory.isOwned(itemId);
  }

  bool isEquipped({required String itemId}) {
    final item = _findItemOrNull(itemId: itemId);
    if (item == null) return false;
    return switch (item.type) {
      ShopItemType.theme => _inventory.equippedThemeId == itemId,
      ShopItemType.sound => _inventory.equippedSoundId == itemId,
      ShopItemType.companionAvatar => _inventory.equippedAvatarId == itemId,
    };
  }

  void purchase({required String itemId, DateTime? purchasedTime}) {
    final item = _findItem(itemId: itemId);
    if (isOwned(itemId: itemId)) {
      throw StateError('Item already owned: $itemId');
    }
    if (item.price > 0) {
      _walletService.spend(
        amount: item.price,
        sourceId: item.id,
        reason: 'Purchased ${item.name}',
        spentAt: purchasedTime,
      );
    }
    _inventory = _inventory.copyWith(
      ownedItemIds: {..._inventory.ownedItemIds, itemId},
    );
  }

  void equip({required String itemId}) {
    final item = _findItem(itemId: itemId);
    if (!isOwned(itemId: itemId)) {
      throw ArgumentError.value(
        itemId,
        'itemId',
        'Item must be owned before equipping',
      );
    }
    _inventory = switch (item.type) {
      ShopItemType.theme => _inventory.copyWith(equippedThemeId: itemId),
      ShopItemType.sound => _inventory.copyWith(equippedSoundId: itemId),
      ShopItemType.companionAvatar => _inventory.copyWith(
        equippedAvatarId: itemId,
      ),
    };
  }

  // ----- Helper functions

  // Return the item if found, or null
  // (used when missing ID shouldn't throw, e.g. isOwned)
  ShopItem? _findItemOrNull({required String itemId}) {
    for (final item in _catalog) {
      if (item.id == itemId) return item;
    }
    return null;
  }

  // Return the item if found
  // or throws ArgumentError (used by purchase/equip)
  ShopItem _findItem({required String itemId}) {
    final item = _findItemOrNull(itemId: itemId);
    if (item == null) {
      throw ArgumentError.value(itemId, 'itemId', 'Unknown shop item ID');
    }
    return item;
  }
}
