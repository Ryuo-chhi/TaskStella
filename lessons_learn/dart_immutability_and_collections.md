
---

## 2. How Immutable `copyWith` + `_replace` Works (Laminated Card Analogy)

Think of `_sessions` as a **binder with numbered slots** (`Slot 0`, `Slot 1`, ...), and each `FocusSession` as a **laminated printed card** (all fields are `final`, so you can't erase or rewrite text on it):

1. **Before `pause`:** Slot `0` holds a laminated card reading `ID: #123 | Status: RUNNING`.
2. **`session.copyWith(status: SessionStatus.paused)`:** You **print a brand-new laminated card** copying all details (`ID: #123`), except with `Status: PAUSED`. The old card is untouched.
3. **`_replace(0, updated)` (`_sessions[0] = updated`):** You **pull the old card out of Slot `0` and slide the new card into Slot `0`**.

Result: The old object was never mutated, and `_sessions` now holds the updated version at the same slot.
