import 'package:task_stella/model/shop_item.dart';
import 'package:task_stella/model/shop_item_type.dart';

class CompanionItem extends ShopItem {
  CompanionItem({
    required super.name,
    required super.price,
    required super.assetPath,
    super.isStarter,
  });

  @override
  ShopItemType get type => ShopItemType.companionAvatar;
}
