import 'package:task_stella/model/shop_item_type.dart';
import 'package:uuid/uuid.dart';

const _uuid = Uuid();

abstract class ShopItem {
  final String id;
  final String name;
  final int price;
  final String assetPath;
  final bool isStarter;

  ShopItem({
    required this.name,
    required this.price,
    required this.assetPath,
    this.isStarter = false,
  }) : assert(name.trim().isNotEmpty, 'Item name cannot be empty'),
       assert(price >= 0, 'Price cannot be negative'),
       assert(assetPath.trim().isNotEmpty, 'Asset path cannot be empty'),
       id = _uuid.v4();

  ShopItemType get type;
}
