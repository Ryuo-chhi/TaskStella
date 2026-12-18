import 'package:task_stella/model/shop_item.dart';
import 'package:task_stella/model/shop_item_type.dart';

class SoundItem extends ShopItem {
  SoundItem({
    required super.name,
    required super.price,
    required super.assetPath,
    super.isStarter,
  });

  @override
  ShopItemType get type => ShopItemType.sound;
}
