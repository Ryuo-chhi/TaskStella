# Flutter Widgets & APIs — Deep Beginner Guide

Every lesson below gives you **two layers**:
- **Quick Idea** — what it does in plain English
- **Under the Hood** — how Dart & Flutter actually execute it (the part lecturers love asking about!)

| # | Topic | Used In | Core Under-the-Hood Concept |
| :---: | :--- | :--- | :--- |
| 1 | **`Timer`** (`dart:async`) | `welcome_screen.dart` *(+ future Focus)* | Dart's single-threaded **Event Loop** & closure retention |
| 2 | **`showDatePicker` / `showTimePicker`** | `date_picker_row.dart` | `async`/`await` suspension & root `Overlay` `DialogRoute` |
| 3 | **`AlertDialog` & `showDialog<bool>`** | `confirm_dialog.dart` | `Completer<T?>` inside `DialogRoute` & route scoping |
| 4 | **`TextField` & `TextEditingController`** | `app_text_field.dart` | **Observer Pattern** (`ValueNotifier<TextEditingValue>`) |
| 5 | **`SharedPreferences`** | `main.dart` | **Platform Channels (`MethodChannel`)** & memory cache |
| 6 | **`PageView` & `PageController`** | `onboarding_screen.dart` | `ScrollController`, `PageScrollPhysics` & fractional `page` |
| 7 | **`AnimatedSwitcher` & `ValueKey`** | `main.dart` | Flutter's **3 Trees** & `Widget.canUpdate()` |
| 8 | **`Stack` & `Positioned`** | `bottom_nav_bar.dart` | **Constraint Protocol** & `RenderBox.hitTest()` |
| 9 | **`Expanded`, `Wrap`, `SingleChildScrollView`** | `screen_header.dart`, `chip_selector.dart`, `segmented_tabs.dart` | `BoxConstraints` (tight, loose, unbounded `∞`) |
| 10 | **Other Phase 3 Widgets** | `task_card.dart`, `progress_bar.dart`, buttons | Controlled state, `AlwaysStoppedAnimation`, **Gesture Arena**, `WidgetStateProperty` |

---

## Lesson 1 — `Timer` (`dart:async`)

**Quick Idea:** Runs a callback after a delay (`Timer`) or repeatedly (`Timer.periodic`).

```dart
Timer? _timer;

@override
void initState() {
  super.initState();
  if (widget.onComplete != null) {
    _timer = Timer(widget.duration, _handleComplete);
  }
}

void _handleComplete() {
  if (!mounted) return;
  widget.onComplete?.call();
}

@override
void dispose() {
  _timer?.cancel();
  super.dispose();
}
```

### Under the Hood
1. **Single-threaded Event Loop (no background thread):**
   Your Dart UI runs on one isolate with **two queues**: the *microtask queue* (high priority) and the *event queue* (taps, frames, I/O, timers). Calling `Timer(duration, fn)` asks the event loop: *"After at least `duration`, push `fn` onto the event queue."* It does **not** block UI frames.
2. **Why `cancel()` in `dispose()` prevents memory leaks:**
   The callback `_handleComplete` captures a reference to `this` (`_WelcomeScreenState`). Until the timer fires or is cancelled, the Event Loop holds a strong reference to that closure, keeping the entire dead `State` object (and its `widget` / `context`) alive in RAM. In widget tests, an uncancelled timer literally **fails the test** with *"A Timer is still pending"*.
3. **Why `Timer.periodic` drifts (Focus Timer tip!):**
   A `Timer.periodic(Duration(seconds: 1), ...)` only guarantees it fires *no earlier* than 1 second—if a frame is busy or the OS throttles the app in the background, ticks slip. In a real Focus Timer, always compute remaining time from **wall-clock time**: `DateTime.now().difference(startedAt)` instead of just doing `seconds--` each tick.

---

## Lesson 2 — `showDatePicker` & `showTimePicker`

**Quick Idea:** Opens built-in calendar/clock popups and returns the chosen date/time asynchronously.

```dart
Future<void> _pickDate(BuildContext context) async {
  final initial = selectedDate ?? DateTime.now();

  final pickedDate = await showDatePicker(
    context: context,
    initialDate: initial,
    firstDate: DateTime(2020),
    lastDate: DateTime(2100),
  );
  if (pickedDate == null || !context.mounted) return;

  if (!includeTime) {
    onDateChanged(pickedDate);
    return;
  }

  final pickedTime = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(initial),
  );
  if (pickedTime == null) {
    onDateChanged(pickedDate);
    return;
  }

  onDateChanged(
    DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    ),
  );
}
```

### Under the Hood
1. **How `await` works without freezing the screen:**
   Dart compiles an `async` function into a **state machine**. When it hits `await showDatePicker(...)`, it pauses `_pickDate`, returns control to the Event Loop so the app keeps rendering at 60/120 fps, and registers the rest of the function as a continuation callback when the returned `Future` completes.
2. **Where the popup lives (`Overlay` + `DialogRoute`):**
   `showDatePicker` calls `Navigator.of(context, rootNavigator: true).push(DialogRoute<DateTime>(...))`. The dialog is NOT a child of `DatePickerRow`—it is mounted in the root `Navigator`'s `Overlay` layer above every screen.
3. **Why `if (!context.mounted) return;` matters:**
   While the user stares at the calendar for 5 seconds, something else could pop or replace the form screen underneath. That detaches `DatePickerRow`'s `Element` from the tree (`context.mounted == false`). Passing a detached `context` to `showTimePicker` throws a runtime assertion error.
4. **Local vs UTC `DateTime`:**
   `DateTime(year, month, day, hour, minute)` creates a **local-timezone** `DateTime`. Comparing `due.year == date.year && due.month == date.month && due.day == date.day` (like `TaskService.tasksForDate`) avoids off-by-one-day bugs caused by mixing UTC and local timestamps.

---

## Lesson 3 — `AlertDialog` & `showDialog<bool>`

**Quick Idea:** Shows a modal confirmation popup and returns `true` (Confirm), `false` (Cancel), or `null` (dismissed).

```dart
static Future<bool?> show(
  BuildContext context, {
  required String title,
  required String message,
}) {
  return showDialog<bool>(
    context: context,
    builder: (_) => ConfirmDialog(title: title, message: message),
  );
}
```

### Under the Hood
1. **`Completer<T?>` inside every `Route`:**
   Every `ModalRoute` (including `DialogRoute<bool>`) holds an internal `popped` `Future` backed by a `Completer<bool?>`.
   - `Navigator.of(context).pop(true)` completes that `Future` with `true`.
   - `Navigator.of(context).pop(false)` completes it with `false`.
   - Tapping the dark scrim barrier or pressing the Android system Back button calls `maybePop()` with **no argument**, completing it with **`null`**.
   That is why the return type is `Future<bool?>` (nullable) and callers must check `if (confirmed == true)`.
2. **Caller `context` vs `builder`'s `dialogContext`:**
   Inside `ConfirmDialog.build(context)`, `Navigator.of(context)` finds the nearest `Navigator` and pops **the dialog route** (the top route on the stack). Remember to always call `pop` from inside the dialog's context (not after destroying the screen) and pass the exact type `T` matching `showDialog<T>`—returning a `String` from a `showDialog<bool>` throws a `TypeError` at runtime!

---

## Lesson 4 — `TextField` & `TextEditingController`

**Quick Idea:** `TextField` renders the input box; `TextEditingController` lets your code read, pre-fill, or clear the text.

```dart
TextField(
  controller: controller,
  maxLines: maxLines,
  style: textTheme.bodyMedium,
  decoration: InputDecoration(
    hintText: hintText,
    enabledBorder: hasError ? errorBorder : null,
    focusedBorder: hasError ? errorBorder : null,
    border: hasError ? errorBorder : null,
  ),
)
```

### Under the Hood
1. **Observer Pattern (`ValueNotifier<TextEditingValue>`):**
   `TextEditingController` extends `ValueNotifier<TextEditingValue>`. Its value isn't just a `String`—it is an immutable `TextEditingValue` containing 3 fields:
   - `text`: the typed string
   - `selection`: cursor offset & highlighted text range
   - `composing`: active IME composition range (important for Khmer, Chinese, Japanese, or Android autocorrect!)
2. **How typing stays in sync:**
   `EditableText` (the low-level widget inside `TextField`) registers a listener via `controller.addListener(...)` and updates `controller.value` whenever the native keyboard sends edits.
3. **Why creating a controller inside `build()` is a bug:**
   Every `setState()` creates a brand-new `TextEditingController` with empty text and cursor offset `0`, wiping user input mid-keystroke **and** leaking the old `ChangeNotifier`'s listener list until garbage collection.
4. **How `InputDecorationTheme` merges:**
   When `AppTextField` sets `enabledBorder: hasError ? errorBorder : null`, passing `null` tells Flutter *"fall back to `Theme.of(context).inputDecorationTheme.enabledBorder`."* That's why our normal state gets the rounded Linen border automatically with zero duplicated code.

---

## Lesson 5 — `SharedPreferences`

**Quick Idea:** Offline key-value storage that remembers small flags (like `'onboarding_completed'`) across app restarts.

```dart
final prefs = await SharedPreferences.getInstance();
final completed = prefs.getBool(_onboardingKey) ?? false;
await prefs.setBool(_onboardingKey, true);
```

### Under the Hood
1. **Platform Channels (`MethodChannel`):**
   Dart code cannot directly write to Android's or iOS's private settings APIs. `SharedPreferences` sends asynchronous binary messages across a **Platform Channel** to native code:
   - **Android:** `SharedPreferences` XML file on disk
   - **iOS / macOS:** `NSUserDefaults`
   - **Web:** browser `localStorage`
   - **Windows:** JSON file in app-data folder
2. **Singleton in-memory cache:**
   The *first* `SharedPreferences.getInstance()` call loads all keys from native disk into a Dart `Map<String, Object>` in RAM. After that:
   - Reads (`getBool`, `getString`) are synchronous reads from RAM.
   - Writes (`setBool`) update RAM immediately and asynchronously flush to disk via the platform channel (returning `Future<bool>`).
3. **Why it's NOT a database:**
   Because the entire key-value file is loaded into RAM at startup, storing thousands of tasks, binary files, or deeply nested relationships slows down launch and risks partial updates. It's ideal for small flags/settings; structured lists belong in SQLite/Drift or a JSON file if persisted later.

---

## Lesson 6 — `PageView` & `PageController`

**Quick Idea:** Swipeable horizontal pages controlled by finger gestures or buttons (`nextPage`, `animateToPage`).

```dart
final PageController _pageController = PageController();
int _currentPage = 0;

PageView(
  controller: _pageController,
  onPageChanged: (index) => setState(() => _currentPage = index),
  children: _slides,
)
```

### Under the Hood
1. **`PageController extends ScrollController`:**
   `PageView` is actually a specialized scrollable `Viewport` paired with **`PageScrollPhysics`**, which calculates snap targets at exact multiples of the viewport width so slides always settle cleanly on a page boundary.
2. **Fractional `controller.page` & `ChangeNotifier`:**
   During a swipe, `controller.page` smoothly changes through decimal values (`0.0 → 0.25 → 0.5 → 1.0`). Packages like `SmoothPageIndicator` attach a listener to `_pageController` (since `ScrollController` is a `ChangeNotifier`) and repaint **only the dots** on every frame—without calling `setState()` on the whole `OnboardingScreen`!
3. **`onPageChanged` vs listener:**
   `onPageChanged(int index)` fires only when the rounded page index changes (perfect for updating `_currentPage` to toggle **Skip** / **Get Started**).
4. **Why `dispose()` is mandatory:**
   Detaches scroll positions and listeners so `ScrollPosition`s aren't retained in memory.

---

## Lesson 7 — `AnimatedSwitcher` & `ValueKey`

**Quick Idea:** Cross-fades smoothly whenever its `child` changes from one screen to another.

```dart
home: AnimatedSwitcher(
  duration: AppTokens.durationMotionLong,
  switchInCurve: AppTokens.curveMotion,
  switchOutCurve: AppTokens.curveMotion,
  child: _buildCurrentScreen(), // returns WelcomeScreen / OnboardingScreen / AppShell
),
```

### Under the Hood
1. **Flutter's 3 Trees:**
   - **Widget tree:** cheap, immutable configuration objects rebuilt frequently in `build()`.
   - **Element tree:** long-lived bridge objects that manage lifecycle (`State`) and decide what to update.
   - **RenderObject tree:** heavy layout/painting objects that actually draw pixels.
2. **How Flutter decides "same widget or new widget?" (`Widget.canUpdate`):**
   ```dart
   static bool canUpdate(Widget oldWidget, Widget newWidget) {
     return oldWidget.runtimeType == newWidget.runtimeType
         && oldWidget.key == newWidget.key;
   }
   ```
   `AnimatedSwitcher` uses `Widget.canUpdate()` to detect when the child changed! If you swapped two `Scaffold` widgets *without* distinct `ValueKey`s, `runtimeType` matches and both keys are `null` → `canUpdate` returns **`true`** → Flutter updates the existing `Element` in place and **skips the fade animation**!
3. **What `AnimatedSwitcher` actually renders during the transition:**
   It puts **both** the outgoing child (fading `1.0 → 0.0`) and incoming child (fading `0.0 → 1.0`) inside a `Stack`, driven by its own internal `AnimationController` and `FadeTransition`. Once the animation completes, the outgoing child is removed and disposed.

---

## Lesson 8 — `Stack` & `Positioned`

**Quick Idea:** Layers widgets back-to-front instead of placing them side-by-side (`Row`) or vertically (`Column`).

```dart
return Stack(
  alignment: Alignment.bottomCenter,
  children: [
    Positioned(
      left: 0, right: 0, top: AppTokens.space24, bottom: 0,
      child: Container(...), // white rounded bar
    ),
    SafeArea(
      top: false,
      child: Row(...), // 5 tabs — Focus pokes into top 24 dp
    ),
  ],
);
```

### Under the Hood
1. **Constraint Protocol ("Constraints go down, Sizes go up, Parent sets position"):**
   - `RenderStack` first lays out all **non-positioned** children (here, the `SafeArea` + `Row` containing the tall **Focus** circle).
   - `RenderStack` sets its own total `size` to fit those non-positioned children (so the height automatically includes the `24 dp` sticking up!).
   - Then `RenderStack` lays out **positioned** children (`Positioned(top: 24, bottom: 0, left: 0, right: 0)`) using **tight constraints** derived from the `Stack`'s final size.
2. **Engine-level Hit-Testing (the exact reason negative `top` breaks taps!):**
   When your finger touches the screen, Flutter walks the RenderObject tree calling `hitTest(result, position)`:
   ```dart
   // Simplified from Flutter's RenderBox.hitTest:
   if (size.contains(position)) {
     if (hitTestChildren(result, position: position)) return true;
   }
   return false;
   ```
   If you used `Positioned(top: -24)` to push the **Focus** button *above* the `Stack`, then touching the upper half gives `position.dy < 0` → `size.contains(position)` is **`false`** → `hitTestChildren` is **never called** → your tap is silently ignored! Leaving `24 dp` inside the `Stack` puts the entire circle inside `size`, so every pixel is tappable.

---

## Lesson 9 — `Expanded`, `Wrap` & `SingleChildScrollView`

**Quick Idea:** Tools that prevent `RenderFlex overflow` on narrow phones (`360 dp`).

### Under the Hood: `BoxConstraints`
Every widget receives `BoxConstraints(minWidth, maxWidth, minHeight, maxHeight)` from its parent. There are 3 key types:
- **Tight:** `min == max` (parent forces an exact size).
- **Loose:** `0 <= size <= max` (child chooses its own size up to `max`).
- **Unbounded:** `max == double.infinity` (no limit — common along the main axis of `Row`, `Column`, and scroll views!).

| Widget | How It Manipulates `BoxConstraints` | Why You Get Errors / Fixes |
| :--- | :--- | :--- |
| **`Expanded`** (`FlexFit.tight`) | `Row` lays out non-flex children first, subtracts their widths from `maxWidth`, then passes the **exact remaining width as tight constraints** to `Expanded` | Fixes overflow on long `Text` titles. **Crashes** inside a `SingleChildScrollView` along the scroll axis because `∞ - used = ∞` (cannot make a tight constraint from infinity!). |
| **`Wrap`** | Lays out children loosely; when `currentLineWidth + childWidth > maxWidth`, creates a new **run** (row) below | Perfect for variable-count pills (`ChipSelector`, `PriorityPill` + due date in `TaskCard`). |
| **`SingleChildScrollView`** | Deliberately gives its child **unbounded** constraints along the scroll axis and clips/scrolls the overflow in its `Viewport` | Lets `SegmentedTabs` scroll horizontally for 5+ filter tabs without crashing on `360 dp` screens. |

---

## Lesson 10 — Deep Notes on Other Phase 3 Widgets

| Widget | What Happens Under the Hood |
| :--- | :--- |
| **`Checkbox`** (`task_card.dart`) | **Controlled (unidirectional) state:** `Checkbox` never flips its own bool. Tapping calls `onChanged(!value)`, the screen calls `TaskService.completeTask()` / `uncompleteTask()`, calls `setState()`, and passes the new `value` back down. By default it uses `MaterialTapTargetSize.padded` to guarantee a **`48 x 48 dp` hit target** around an `18 dp` box. |
| **`LinearProgressIndicator` + `ClipRRect`** (`progress_bar.dart`) | Passing `value: clampedRatio` makes it *determinate* (no looping animation controller allocated). `AlwaysStoppedAnimation<Color>(colors.primary)` wraps a static `Color` in the `Animation<Color?>` interface without allocating a ticker. `ClipRRect` inserts a rounded-rectangle clip layer over its rectangular bar. |
| **`GestureDetector`** (`task_card.dart`, `bottom_nav_bar.dart`) | Enters Flutter's **Gesture Arena** when a finger touches down. When a `GestureDetector` sits inside a scrollable `ListView`, the arena decides whether the user meant a **tap** or a **vertical drag/scroll**—if the finger moves past `kTouchSlop` (`18 dp`), the scroll wins and `onTap` is cancelled automatically. |
| **`ElevatedButton.styleFrom` / `TextButton.styleFrom`** (`primary_button.dart`, `secondary_button.dart`) | A convenience builder that generates **`WidgetStateProperty<Color?>`** resolvers behind the scenes, automatically switching between `backgroundColor` and `disabledBackgroundColor` whenever `onPressed` is `null`. |

---

## Lesson 11 — `PopScope` (Intercepting Back Navigation)

**Quick Idea:** `PopScope` lets a screen or modal sheet intercept a back navigation attempt before Flutter closes it (for example, to ask `"Discard changes?"` when the user has unsaved edits).

- **Where we DO use it:** `lib/ui/widgets/form_bottom_sheet.dart` (`AddEditTaskScreen`, `AddEditAssignmentScreen`, `AddSubtaskSheet`) — blocks dismissal when `hasUnsavedChanges == true`.
- **Where we removed it:** `lib/ui/screens/assignments/assignment_detail_screen.dart` — because `AssignmentsScreen` already calls `setState(() {})` unconditionally after `await Navigator.push(...)`, returning `null` on system Back works fine without `PopScope`.

### Under the Hood
1. When the user presses the **system Back button**, swipes back on iOS, or taps the dimmed scrim behind a modal bottom sheet, Flutter calls **`Navigator.maybePop()`**.
2. `maybePop()` checks every active `PopScope` on that route:
   - **`canPop: true`** → Flutter pops the route normally and fires `onPopInvokedWithResult(didPop: true, result)`.
   - **`canPop: false`** → Flutter **cancels** the pop and fires `onPopInvokedWithResult(didPop: false, result)`. Inside that callback you can show a `"Discard changes?"` dialog and, if confirmed, call **`Navigator.pop()`** manually (which bypasses `PopScope` and actually closes the route).
3. **Important `showModalBottomSheet` gotcha:** Flutter's built-in sheet drag (`enableDrag: true`) calls `Navigator.pop()` directly—**bypassing `PopScope`**. That is why `FormBottomSheet` sets `enableDrag: false` and handles downward swipe gestures itself with `GestureDetector` so unsaved edits cannot be silently swiped away.

### When NOT to Use `PopScope`
- If a screen has no unsaved form edits and the caller always refreshes on return (like `AssignmentDetailScreen` → `AssignmentsScreen`), just return `Scaffold(...)` directly. Keeping `PopScope` only where it protects user input keeps your code simpler.

---

## Deep Interview Checklist (Test Yourself!)
Try explaining these in 2–3 sentences without looking back:
1. Does `Timer` create a new thread? What happens in RAM if you forget `_timer?.cancel()` in `dispose()`?
2. Why can `context` become invalid after an `await showDatePicker(...)`, and what check prevents a crash?
3. What internal Dart object resolves `showDialog<bool>` when you call `Navigator.pop(true)`, and why is the return type `bool?`?
4. Why is `TextEditingController` a `ValueNotifier<TextEditingValue>` rather than just a `String`?
5. How does `SharedPreferences` talk to Android/iOS, and why shouldn't you store a huge task database in it?
6. How does `AnimatedSwitcher` use `runtimeType` and `Key` (`Widget.canUpdate`) to decide whether to animate?
7. What does `RenderBox.hitTest()` check first that causes negative `Positioned(top: -24)` buttons to ignore taps?
8. Why does putting `Expanded` directly inside a vertical `SingleChildScrollView` throw a layout exception?
9. What is the difference between `Navigator.maybePop()` and `Navigator.pop()`, and why does `FormBottomSheet` set `enableDrag: false` when using `PopScope`?
