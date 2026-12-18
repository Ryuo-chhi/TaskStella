
---

## 5. Constructor Dependency Injection & Defensive Copy (`List.from`)

```dart
FocusService({
  required WalletService walletService,
  required ShopService shopService,
  List<FocusSession>? initialSessions,
}) : _walletService = walletService,
     _shopService = shopService,
     _sessions = List<FocusSession>.from(initialSessions ?? const []);
```

1. **Constructor Dependency Injection (`walletService`, `shopService`):**
   Passing services into the constructor instead of creating `WalletService()` inside `FocusService` guarantees that `FocusService`, `ShopService`, and the UI all share the **exact same wallet and inventory**—and makes unit tests easy to isolate with fresh test instances.
2. **Optional `initialSessions`:**
   Lets tests seed existing sessions directly (and later lets Milestone 4 load saved sessions from storage) while allowing normal app code to omit it.
3. **Why `List<FocusSession>.from(initialSessions ?? const [])`:**
   * Creates a **new mutable copy** owned privately by `FocusService`, so `_sessions.add(...)` always works (even if `initialSessions` was `null` or `const []`).
   * Protects `_sessions` from external mutation if the caller keeps a reference to the list they passed in.
4. **Why assign in the initializer list (`:`):**
   Dart does not allow private named parameters (`required this._walletService`), so we accept public parameter names and assign them to `final` private fields in the initializer list.
