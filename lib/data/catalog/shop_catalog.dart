import 'package:task_stella/model/companion_item.dart';
import 'package:task_stella/model/shop_item.dart';
import 'package:task_stella/model/sound_item.dart';
import 'package:task_stella/model/theme_item.dart';

/// Builds the bundled offline shop catalog.
///
/// Call once at app startup and pass the returned list to `ShopService`,
/// since each [ShopItem] generates a unique UUID when instantiated.
List<ShopItem> buildShopCatalog() {
  return List<ShopItem>.unmodifiable([
    // --- Sounds ---
    SoundItem(
      name: 'Rain',
      price: 0,
      assetPath: 'assets/sounds/rain.mp3',
      isStarter: true,
    ),
    SoundItem(name: 'Cafe', price: 60, assetPath: 'assets/sounds/cafe.mp3'),
    SoundItem(
      name: 'Ocean waves',
      price: 120,
      assetPath: 'assets/sounds/ocean.mp3',
    ),
    SoundItem(
      name: 'Forest',
      price: 120,
      assetPath: 'assets/sounds/forest.mp3',
    ),
    SoundItem(
      name: 'Fireplace',
      price: 120,
      assetPath: 'assets/sounds/fireplace.mp3',
    ),
    SoundItem(
      name: 'White noise',
      price: 300,
      assetPath: 'assets/sounds/white_noise.mp3',
    ),

    // --- Backgrounds (Themes) ---
    ThemeItem(
      name: 'Cream Meadow',
      price: 0,
      assetPath: 'assets/themes/cream_meadow',
      isStarter: true,
    ),
    ThemeItem(
      name: 'Sage Hills',
      price: 80,
      assetPath: 'assets/themes/sage_hills',
    ),
    ThemeItem(
      name: 'Moonlit Lavender',
      price: 120,
      assetPath: 'assets/themes/moonlit_lavender',
    ),

    // --- Mascots ---
    CompanionItem(
      name: 'Study Frog',
      price: 0,
      assetPath: 'assets/mascots/Mascot.png',
      isStarter: true,
    ),
    CompanionItem(
      name: 'Popmelon',
      price: 100,
      assetPath: 'assets/mascots/popmelon.jpg',
    ),
    CompanionItem(
      name: 'Panda',
      price: 120,
      assetPath: 'assets/mascots/panda.jpg',
    ),
    CompanionItem(
      name: 'Cute Girl',
      price: 150,
      assetPath: 'assets/mascots/cute-girl.jpg',
    ),
  ]);
}
