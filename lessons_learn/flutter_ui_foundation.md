# Flutter UI Foundation — Lessons Learned

A beginner-friendly study guide covering everything built on branch **`feature/ui-foundation`**.

| Area | Files | Main Idea |
| :--- | :--- | :--- |
| **Theme & Tokens** | `lib/ui/theme/app_tokens.dart`, `app_colors.dart`, `app_theme.dart` | Keep all colors, sizes, radii, and fonts in one place |
| **Startup Flow** | `lib/main.dart`, `welcome_screen.dart`, `onboarding_screen.dart` | Timers, `PageView`, `SharedPreferences`, and smooth fades |
| **App Frame & Nav** | `lib/ui/screens/app_shell.dart`, `lib/ui/widgets/bottom_nav_bar.dart` | One shared frame holding 5 tabs + custom raised center button |
| **Shared Widgets** | `lib/ui/widgets/*.dart` (18 reusable widgets + helper) | Build small `StatelessWidget` blocks reused across screens |
| **Widget Tests** | `test/ui/*.dart` | Test UI taps, states, storage, and narrow `360 dp` screens |

---

## Part 0 — Beginner Glossary (Read This First!)

### 0.1 Mobile UI Units & Sizing

| Term | Full Name | Plain-English Meaning | Example in TaskStella |
| :--- | :--- | :--- | :--- |
| **`dp`** | Density-independent pixel *(logical pixel)* | A size unit that looks roughly the **same physical size** on every phone screen, whether the phone is low-res or sharp 3x retina. In Flutter, plain numbers like `16`, `24`, `48` are already in `dp` (`1 dp` can be `2 px` or `3 px` on screen). | `AppTokens.space16` (`16 dp`), `360 dp` narrow phone test |
| **`sp`** | Scale-independent pixel | Like `dp`, but **only for text**. If a student turns up the font size in their phone Settings, `sp` text grows bigger so it stays readable. | `12 sp` minimum text size, `28 sp` header title |
| **`touchTarget`** | Minimum touch target (`minTouchTarget`) | The smallest invisible **finger-tap area** a button should have so it is easy to hit without mis-tapping. Material Design's standard minimum is **`48 x 48 dp`**, even if the icon inside looks smaller (like `20` or `24 dp`). | `AppTokens.minTouchTarget = 48.0` on buttons, `SectionHeader`, `SegmentedTabs` |
| **`double.infinity`** | Fill all available space | Tells a widget: *"stretch as wide as your parent allows."* Never use it inside an unbounded `Row` or scrolling container without `Expanded`. | `PrimaryButton`, `SecondaryButton`, `SegmentedTabs` |

### 0.2 Everyday Flutter Layout Terms

#### `overflow: TextOverflow.ellipsis` + `maxLines: 1` + `Expanded`
Look at **`lib/ui/widgets/screen_header.dart`** (lines 41–48):

```dart
Expanded(
  child: Text(
    title,
    maxLines: 1,
    overflow: TextOverflow.ellipsis,
    style: textTheme.headlineLarge,
  ),
),
```

- **`Expanded`**: tells `Text` inside a `Row` *"take whatever width is left after the close icon and trailing widget."* Without `Expanded`, a long title crashes past the right edge with the yellow/black **`RenderFlex overflow`** stripe!
- **`maxLines: 1`**: keeps the title on a single line instead of wrapping onto 2–3 lines.
- **`TextOverflow.ellipsis`**: when the title is still too long to fit, cuts it off cleanly with **`...`** (e.g., `"Very Long Assignme..."`).

#### Other Layout Basics

| Term | Plain-English Meaning | Example |
| :--- | :--- | :--- |
| **`mainAxisSize: MainAxisSize.min`** | Tells a `Row` or `Column` to **hug its children** tightly instead of stretching across the whole width/height (`max` is the default). | `PriorityPill`, `StatusChip`, `DestructiveTextButton` |
| **`SafeArea`** | Automatically adds padding so your UI stays clear of the phone's **notch, status bar, and bottom gesture bar**. `SafeArea(top: false)` protects only the bottom. | `BottomNavBar`, `AppShell` placeholders |
| **`EdgeInsets`** | How we specify padding/spacing on each side: `.all(16)` (all 4 sides), `.symmetric(horizontal: 16, vertical: 8)`, `.only(top: 24)`, `.fromLTRB(left, top, right, bottom)`. | `ScreenHeader`, `TaskCard`, `PrimaryButton` |
| **`tooltip`** | Short text shown when a user **long-presses** an icon button, and read aloud by screen readers for blind users. | `'Close'` in `ScreenHeader`, `'Add'` in `FloatingAddButton`, `'Delete task'` in `TaskCard` |
| **`BuildContext context`** | A widget's **address in the widget tree**. You pass it to helpers like `Theme.of(context)`, `AppColors.of(context)`, and `Navigator.of(context)` so Flutter can look up parent settings. | Every `build(BuildContext context)` method |
| **`super.key`** | Passes an optional ID (`Key`) to the parent `StatelessWidget`/`StatefulWidget` so Flutter can track which widget is which when items move or swap. | `const ScreenHeader({super.key, ...})` |

### 0.3 Dart Syntax You See Everywhere in Our Widgets

#### Collection `if` and Spread (`...[ ]`)
In **`screen_header.dart`**:

```dart
children: [
  if (onClose != null) ...[
    IconButton(onPressed: onClose, ...),
    const SizedBox(width: AppTokens.space4),
  ],
  Expanded(child: Text(title, ...)),
],
```

- **`if (onClose != null)`**: only add the close button if the screen actually gave us an `onClose` callback.
- **`...[ ]` (spread operator)**: "unpack" the list `[IconButton, SizedBox]` so **both** widgets get placed directly into the `Row`'s `children` list (instead of nesting a list inside a list).

#### Collection `for`
Builds repeated widgets directly inside `children: [...]` without writing a separate helper function:

```dart
for (final option in options)
  _buildChip(context, colors, textTheme, option),
```

#### Null-Safety Quick Table (`?`, `?.`, `??`, `!`)

| Symbol | Name | Meaning | Real Example |
| :--- | :--- | :--- | :--- |
| **`?`** | Nullable type | Value is allowed to be `null` (empty/missing) | `final Widget? trailing;` (optional trailing widget) |
| **`?.`** | Null-aware access | "Only call this if the left side is **not** `null`; otherwise return `null`" | `textTheme.labelSmall?.copyWith(...)` |
| **`??`** | Default fallback | "If the left side is `null`, use the right side instead" | `prefs.getBool(_onboardingKey) ?? false` |
| **`!`** | Null-check assertion | "I **promise** this is not `null` right now" — only use right after checking `!= null`! | `if (trailing != null) ...[ trailing! ]` |

#### `const` and leading `_`
- **`const`** (e.g., `const SizedBox(height: 8)`): tells Flutter this widget never changes, so Flutter can reuse the exact same object in memory instead of rebuilding it.
- **Leading `_`** (e.g., `_TabPlaceholder`, `_currentIndex`): in Dart, starting a name with `_` makes it **private to that single file** (similar to `private` in Java/C++).

---

## Part 1 — Theme & Design Tokens (`lib/ui/theme/`)

### 1.1 No "magic numbers" (`AppTokens`)
Instead of writing random numbers like `20`, `28`, or `999` in every widget, we store them once in `AppTokens`:

```dart
abstract final class AppTokens {
  static const double space8 = 8.0;
  static const double space16 = 16.0;
  static const double radiusPill = 999.0;
  static const double minTouchTarget = 48.0;
}
```

- **`abstract final class`**: means "nobody can create an object with `AppTokens()` or extend it"—it is only a container for constants.
- **`static const`**: shared across the whole app, locked at compile time, and fast.
- **Why it helps**: if you want to make all cards rounder later, you change **1 line** instead of 20 files.

### 1.2 Name colors by **role**, not by color (`AppColors`)
We use `ThemeExtension<AppColors>` so widgets ask for what a color **does**, not what it looks like:

- **Bad:** `greenButton`, `pinkCard`, `redText`
- **Good:** `colors.primary`, `colors.tintPeach`, `colors.alert`

Inside any widget's `build(BuildContext context)`:

```dart
final colors = AppColors.of(context);
```

This makes runtime theme switching (e.g., Cream Meadow → Cozy Night) possible later without rewriting any widget code.

### 1.3 Global styles in `AppTheme.build()`
`AppTheme.build()` sets up:
- **`colorScheme` & `scaffoldBackgroundColor`** so Material widgets automatically match your palette.
- **`TextTheme`** using the local **Nunito** `.ttf` font files (100% offline, declared in `pubspec.yaml`).
- **`inputDecorationTheme`** so every `TextField` gets rounded corners (`radiusInput = 20`) and padding automatically.

---

## Part 2 — Lifecycle, Timers & Local Storage

### 2.1 `initState()`, `dispose()`, and `mounted`
A `StatefulWidget` lives through a lifecycle:

| Method | When it runs | What we do inside |
| :--- | :--- | :--- |
| **`initState()`** | **Once**, when the screen is first created | Create the 5 services, start `Timer`, load `SharedPreferences` |
| **`build()`** | **Many times** (every `setState` or rotation) | Return widgets only — **never** create services or start timers here! |
| **`dispose()`** | **Once**, when the screen is removed forever | Cancel `Timer`, dispose `PageController` / `TextEditingController` |

**Why we check `if (!mounted) return;`:**
After an `await` (like reading `SharedPreferences`) or inside a `Timer`, the user might have already closed the screen. Calling `setState()` on a removed screen crashes Flutter—checking `mounted` prevents that crash.

### 2.2 Remembering onboarding with `SharedPreferences`
`SharedPreferences` saves tiny key-value data on the device (even after closing the app):

```dart
final prefs = await SharedPreferences.getInstance();
final completed = prefs.getBool(_onboardingKey) ?? false;
```

- **`async` / `await`**: reading device storage takes a tiny moment, so Dart runs it without freezing the UI.
- **`?? false`**: on the very first launch, the key doesn't exist yet (`null`), so it safely defaults to `false`.

### 2.3 Smooth fades with `AnimatedSwitcher` + `ValueKey`
In `MainApp`, wrapping the current screen in `AnimatedSwitcher` tells Flutter: *"whenever the child's `key` changes (e.g., `'welcome'` → `'onboarding'` → `'app_shell'`), cross-fade smoothly."*

Without different `ValueKey`s, Flutter might think it's the same type of widget and skip the animation.

---

## Part 3 — Architecture: `MainApp`, `AppShell` & `BottomNavBar`

### 3.1 Creating services **once** with `late final`
In `lib/main.dart`:

```dart
late final WalletService _walletService;
late final ShopService _shopService;
late final FocusService _focusService;
```

- **`late`**: "I'll assign this inside `initState()` before anything reads it."
- **`final`**: "Once assigned, it can never be replaced."
- **Why in dependency order?** `ShopService` needs `_walletService`, and `FocusService` needs **both** `_walletService` and `_shopService`.
- **Why in `MainApp`?** So **every tab shares the exact same** tasks, assignments, coins, and inventory. If you created `TaskService()` inside `build()`, every `setState()` would wipe all your tasks!

### 3.2 Lifting State Up (`AppShell` owns `_currentIndex`)
- **`AppShell`** (`StatefulWidget`) holds the active tab number: `int _currentIndex`.
- **`BottomNavBar`** (`StatelessWidget`) does **not** hold `_currentIndex`. It only:
  1. **Displays** the `currentIndex` it was given.
  2. **Calls** `onTabSelected(index)` when the user taps a tab.

**Benefit:** Other screens (like `HomeScreen`'s `"Start 25m Focus"` button) can switch to tab `2` using the **same** callback, with one single source of truth.

### 3.3 `switch (_currentIndex)` vs `IndexedStack` vs `Navigator.push`

| Approach | What it does | Best used for |
| :--- | :--- | :--- |
| **`switch (_currentIndex)`** *(what we use)* | Keeps `BottomNavBar` fixed and builds the newly selected tab fresh from the services | **Top-level bottom tabs** — balances & task lists stay automatically up to date |
| **`IndexedStack`** | Keeps all 5 tabs alive in memory at once | Tabs where losing scroll position matters — **con:** switching back does *not* re-run `initState()`, so data can go stale |
| **`Navigator.push`** | Pushes a brand-new full screen on top with a Back stack | **Detail & form screens** (`AddEditTaskScreen`, `AssignmentDetailScreen`, `FocusTimerScreen`) — hides `BottomNavBar` automatically |

### 3.4 Custom `BottomNavBar` `Stack` overhang trick
Because the round **Focus** button sticks up above the white bar, Flutter's built-in `BottomNavigationBar` would clip it. Our custom `Stack` solves this:

```text
+-----------------------------------+  <- Top of BottomNavBar widget
|            ( Focus )              |  <- Transparent 24 dp top space (inside bounds!)
|   +--------(       )----------+   |  <- White rounded bar starts at top: 24 dp
|   | Home  Planner  Shop Prof. |   |  <- Row aligned to bottom so all 5 labels line up
+---+---------------------------+---+
```

- **Important Flutter gotcha:** If you push a button *outside* its parent using negative `Positioned(top: -24)`, taps on the sticking-out top half get ignored! Keeping the `24 dp` empty space **inside** the `Stack` guarantees the whole circle is tappable.
- **`GestureDetector` + `Container(color: Colors.transparent)`**: ensures the empty padding around each icon/label is also easy to tap, not just the thin icon lines.

---

## Part 4 — Dart & Flutter Patterns in Shared Widgets (`lib/ui/widgets/`)

### 4.1 Callbacks: `VoidCallback` vs `ValueChanged<T>`
Widgets notify their parent screen when the user interacts:

| Type | Meaning | Example in TaskStella |
| :--- | :--- | :--- |
| **`VoidCallback`** | "Something was tapped" (no value) | `PrimaryButton.onPressed`, `TaskCard.onToggle`, `TaskCard.onDelete` |
| **`ValueChanged<int>`** | "Here is the new `int` value" | `BottomNavBar.onTabSelected`, `SegmentedTabs.onSelected` |
| **`ValueChanged<DateTime?>`** | "Here is the new date (or `null` if cleared)" | `DatePickerRow.onDateChanged` |

### 4.2 Generics (`ChipSelector<T>`)
By writing `class ChipSelector<T>`, the **same** widget works for `Priority`, duration `int`s (`15`, `25`, `45`), or any other type:

- `labelBuilder` converts an option into text (e.g., `Priority.high` → `'High'`).
- Optional `iconBuilder`, `colorBuilder`, and `selectedFillBuilder` let `ChipSelector` match Figma's `PriorityOption` (flag + soft tint + check mark) without hard-coding `Priority` inside the widget!

### 4.3 `factory` constructors, Dart 3 `switch` expressions & records
In `PriorityPill` and `StatusChip`, we use two clean Dart 3 features:

1. **Records + `switch` expression** (return multiple values at once with zero `break` boilerplate):
   ```dart
   final (String label, Color textColor, Color tintFill) = switch (priority) {
     Priority.low => ('Low', colors.primary, colors.tintSage),
     Priority.medium => ('Medium', colors.warning, colors.tintButter),
     Priority.high => ('High', colors.alert, colors.tintPeach),
   };
   ```
   Bonus: Dart checks **exhaustiveness**—if you ever add a new enum value, the compiler reminds you to handle it!

2. **`factory` constructor** (`StatusChip.fromAssignmentStatus(status)`):
   A named helper constructor that translates an `AssignmentStatus` enum into the right label, icon, and color variant automatically.

### 4.4 Async dialogs & pickers (`showDatePicker`, `ConfirmDialog.show`)
Both `showDatePicker` and `showDialog<bool>` return a `Future` that finishes when the user closes the popup:

```dart
final confirmed = await ConfirmDialog.show(
  context,
  title: 'Delete this task?',
  message: 'This action cannot be undone.',
);
```

- Inside `ConfirmDialog`, Cancel calls `Navigator.of(context).pop(false)` and Delete calls `Navigator.of(context).pop(true)`.
- Inside `DatePickerRow._pickDate`, we check `if (pickedDate == null || !context.mounted) return;` before opening the time picker or calling `onDateChanged`.

### 4.5 Safe, responsive & accessible UI habits
- **Never color alone:** `PriorityPill` and `StatusChip` always show **both an icon and a text label**, so color-blind users still understand every state.
- **Avoid overflow on `360 dp` screens:**
  - `Expanded` gives text the remaining horizontal space in a `Row`.
  - `maxLines` + `TextOverflow.ellipsis` stops long titles from pushing off-screen.
  - `Wrap` drops pills/chips onto the next line automatically.
  - `SingleChildScrollView(scrollDirection: Axis.horizontal)` lets `SegmentedTabs` scroll safely when there are `5+` tabs.
- **Defensive math:** `ratio.clamp(0.0, 1.0)` in `ProgressBar` prevents `LinearProgressIndicator` from crashing or drawing weirdly if a ratio is ever negative or over `1.0`.
- **Visual layering from Figma:**
  - Tinted `TaskCard`s use a **white** `PriorityPill`.
  - White `AssignmentCard`s use a **`tinted: true`** `PriorityPill`.

---

## Part 5 — Widget Testing Basics (`test/ui/`)

| Tool | What it does | Example |
| :--- | :--- | :--- |
| **`tester.pumpWidget(w)`** | Renders the widget for the first time | Launch `MainApp` or `AppShell` |
| **`tester.pump(duration)`** | Moves time forward by a fixed amount | Fast-forward `WelcomeScreen`'s 2-second timer |
| **`tester.pumpAndSettle()`** | Waits until all animations finish | After tapping `Skip` or opening `ConfirmDialog` |
| **`find.text` / `byType` / `byIcon`** | Locates widgets on screen | `expect(find.byType(BottomNavBar), findsOneWidget)` |
| **`tester.tap(...)`** | Simulates a user finger tap | Switch tabs or click `Delete` |
| **`SharedPreferences.setMockInitialValues({})`** | Fake in-memory storage for tests | Test first launch vs returning launch |
| **`tester.view.physicalSize = Size(360, 640)`** | Pretends the test screen is a small phone | Catch `RenderFlex` overflow bugs early (`addTearDown(tester.view.reset)` cleans up!) |

---

## Part 6 — Lecturer Interview Cheat Sheet

Quick 1–2 sentence answers for questions you might be asked about this branch:

1. **Why do you use `AppColors` and `AppTokens` instead of hex codes and pixel numbers?**
   To keep styling consistent across all screens and allow swapping themes at runtime by changing only one `AppColors` instance instead of editing every widget.
2. **Why did you create the 5 services in `MainApp.initState()`?**
   Creating them once at the root ensures every tab shares the same data and prevents `build()` rebuilds from resetting in-memory tasks, assignments, or coins.
3. **Why does `BottomNavBar` stay a `StatelessWidget`?**
   `AppShell` owns `_currentIndex` as the single source of truth; `BottomNavBar` only displays it and sends taps up through `onTabSelected` so other screens (like `HomeScreen`) can switch tabs too.
4. **Why use `switch (_currentIndex)` instead of `Navigator.push` or `IndexedStack` for bottom tabs?**
   `Navigator.push` is for deeper detail/form screens with a Back stack, while `switch` keeps `BottomNavBar` fixed and rebuilds the active tab fresh so service data is never stale.
5. **Why couldn't you use Flutter's built-in `BottomNavigationBar`?**
   It clips children to its rectangle, which would cut off the raised center **Focus** button; building a custom `Stack` with a transparent top overhang keeps the protruding circle visible and tappable.
6. **What is `if (!mounted) return;` for?**
   After an `await` or timer callback, the widget may already be gone from the screen; checking `mounted` stops `setState()` from crashing.
7. **How does `ChipSelector<T>` stay reusable?**
   It uses a Dart generic `<T>` and builder callbacks (`labelBuilder`, optional `iconBuilder` / `colorBuilder`) so one widget works for `Priority`, timer durations, or any enum.
8. **How do you make sure a UI change doesn't break narrow phones?**
   We test key widgets (`BottomNavBar`, `SegmentedTabs`, `TaskCard`, `AssignmentCard`) on a simulated `360 x 640` viewport and assert `tester.takeException()` is `null`.
