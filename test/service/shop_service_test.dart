import 'package:flutter_test/flutter_test.dart';
import 'package:task_stella/model/companion_item.dart';
import 'package:task_stella/model/shop_item_type.dart';
import 'package:task_stella/model/sound_item.dart';
import 'package:task_stella/model/theme_item.dart';
import 'package:task_stella/model/transaction_type.dart';
import 'package:task_stella/model/wallet.dart';
import 'package:task_stella/service/shop_service.dart';
import 'package:task_stella/service/wallet_service.dart';

void main() {
  late WalletService walletService;
  late ShopService shopService;
  late ThemeItem defaultTheme;
  late ThemeItem khmerNewYearTheme;
  late SoundItem rainingSound;
  late CompanionItem foxAvatar;
  final fixedTime = DateTime(2026, 12, 2, 11, 30, 0);

  setUp(() {
    defaultTheme = ThemeItem(
      name: 'Default Light',
      price: 0,
      assetPath: 'assets/themes/default.png',
      isStarter: true,
    );
    khmerNewYearTheme = ThemeItem(
      name: 'Khmer New Year',
      price: 50,
      assetPath: 'assets/themes/khmer_new_year.png',
    );
    rainingSound = SoundItem(
      name: 'Soft Rain',
      price: 100,
      assetPath: 'assets/sounds/rain.mp3',
    );
    foxAvatar = CompanionItem(
      name: 'Study Fox',
      price: 40,
      assetPath: 'assets/avatars/fox.png',
    );

    walletService = WalletService(initialWallet: Wallet(balance: 100));
    shopService = ShopService(
      walletService: walletService,
      catalog: [defaultTheme, khmerNewYearTheme, rainingSound, foxAvatar],
    );
  });

  group('ShopService.purchase', () {
    test('deducts coins, marks item owned, and logs purchase transaction', () {
      shopService.purchase(
        itemId: khmerNewYearTheme.id,
        purchasedTime: fixedTime,
      );

      expect(walletService.balance, 50);
      expect(shopService.isOwned(itemId: khmerNewYearTheme.id), isTrue);
      expect(walletService.history().first.type, TransactionType.purchase);
      expect(walletService.history().first.amount, -50);
      expect(walletService.history().first.createdAt, fixedTime);
    });

    test('rejects insufficient coins without deducting or unlocking', () {
      walletService = WalletService(initialWallet: Wallet(balance: 40));
      shopService = ShopService(
        walletService: walletService,
        catalog: [defaultTheme, khmerNewYearTheme, rainingSound, foxAvatar],
      );

      expect(
        () => shopService.purchase(itemId: rainingSound.id),
        throwsStateError,
      );
      expect(walletService.balance, 40);
      expect(shopService.isOwned(itemId: rainingSound.id), isFalse);
    });

    test('rejects purchasing an already owned item', () {
      shopService.purchase(itemId: khmerNewYearTheme.id);
      expect(
        () => shopService.purchase(itemId: khmerNewYearTheme.id),
        throwsStateError,
      );
    });
    test('allows purchasing when item price equals exact balance', () {
      shopService.purchase(itemId: rainingSound.id);
      expect(walletService.balance, 0);
      expect(shopService.isOwned(itemId: rainingSound.id), isTrue);
    });
  });

  group('ShopService.equip', () {
    test('equips owned theme and replaces previous theme', () {
      shopService.equip(itemId: defaultTheme.id);
      expect(shopService.inventory.equippedThemeId, defaultTheme.id);

      shopService.purchase(itemId: khmerNewYearTheme.id);
      shopService.equip(itemId: khmerNewYearTheme.id);
      expect(shopService.inventory.equippedThemeId, khmerNewYearTheme.id);
    });

    test('rejects equiping an unowned item', () {
      expect(
        () => shopService.equip(itemId: khmerNewYearTheme.id),
        throwsArgumentError,
      );
    });

    test('equips owned sound and companion avatar into their own slots', () {
      shopService.purchase(itemId: foxAvatar.id);
      shopService.equip(itemId: foxAvatar.id);
      expect(shopService.inventory.equippedAvatarId, foxAvatar.id);

      walletService = WalletService(initialWallet: Wallet(balance: 200));
      shopService = ShopService(
        walletService: walletService,
        catalog: [defaultTheme, khmerNewYearTheme, rainingSound, foxAvatar],
      );
      shopService.purchase(itemId: rainingSound.id);
      shopService.equip(itemId: rainingSound.id);
      expect(shopService.inventory.equippedSoundId, rainingSound.id);
    });
  });

  group('ShopService.itemsByType', () {
    test('returns only catalog items matching the requested type', () {
      final themes = shopService.itemsByType(type: ShopItemType.theme);
      final sounds = shopService.itemsByType(type: ShopItemType.sound);

      expect(themes, [defaultTheme, khmerNewYearTheme]);
      expect(sounds, [rainingSound]);
    });

    test('returns empty unmodifiable list when no items match type', () {
      final emptyShop = ShopService(
        walletService: walletService,
        catalog: [defaultTheme],
      );

      final sounds = emptyShop.itemsByType(type: ShopItemType.sound);
      expect(sounds, isEmpty);
      expect(() => sounds.clear(), throwsUnsupportedError);
    });
  });

  group('ShopService.isOwned', () {
    test(
      'treats default item as owned from start and paid items as unowned',
      () {
        expect(shopService.isOwned(itemId: defaultTheme.id), isTrue);
        expect(shopService.isOwned(itemId: khmerNewYearTheme.id), isFalse);
      },
    );

    test('returns false for unknown item ID without throwing', () {
      expect(shopService.isOwned(itemId: 'unknown-id'), isFalse);
    });
  });

  group('ShopService.isEquipped', () {
    test('returns true only for the currently equipped item in its slot', () {
      expect(shopService.isEquipped(itemId: defaultTheme.id), isFalse);

      shopService.equip(itemId: defaultTheme.id);
      expect(shopService.isEquipped(itemId: defaultTheme.id), isTrue);
      expect(shopService.isEquipped(itemId: khmerNewYearTheme.id), isFalse);

      shopService.purchase(itemId: khmerNewYearTheme.id);
      shopService.equip(itemId: khmerNewYearTheme.id);
      expect(shopService.isEquipped(itemId: defaultTheme.id), isFalse);
      expect(shopService.isEquipped(itemId: khmerNewYearTheme.id), isTrue);
    });

    test('returns false for unknown item ID without throwing', () {
      expect(shopService.isEquipped(itemId: 'unknown-id'), isFalse);
    });
  });
}
