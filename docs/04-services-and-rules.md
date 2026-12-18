# 04 Services and Business Rules

Services hold the business logic. They are plain Dart classes with no Flutter imports, so every operation can be unit tested. The course asks for **at least 2 services**, **rules beyond CRUD**, and **at least 1 operation involving several entities**. TaskStella has five services for Milestone 2. The operations marked **multi-entity** are the ones to highlight in presentations.

Every operation below lists its rules and its invalid cases. Each row maps directly to tests (see [05-testing.md](05-testing.md)).

## Overview

| Service | Owns | Data Storage (Milestone 2) | Depends on | Author |
|---|---|---|---|---|
| **TaskService** | Tasks | Direct in-memory `List<Task>` *(Repository optional)* | None | Tiek Chhunhour |
| **AssignmentService** | Assignments, Subtasks | Direct in-memory `List<Assignment>` *(Repository optional)* | None | Tiek Chhunhour |
| **FocusService** | Focus sessions | Direct in-memory `List<FocusSession>` *(Repository optional)* | WalletService, ShopService | Yeat David |
| **WalletService** | Balance and coin history | Direct in-memory `Wallet` (immutable `history`) | None | Yeat David |
| **ShopService** | Purchases and equipping | Unmodifiable catalog + user `Inventory` | WalletService | Yeat David |

*WalletService is the only class allowed to change the coin balance. Other services invoke its methods to award or spend coins.*

> [!NOTE]
> **Data Storage in Repositories is Optional Right Now:**  
> For Milestone 2, storing data through dedicated `Repository` classes is **completely optional**. Services manage their own state directly in in-memory collections (e.g. `List<Task> _tasks` inside `TaskService`). This keeps Milestone 2 lightweight, simple, and 100% unit-testable. The abstract repository layer (`TaskRepository`, etc.) is an optional architecture pattern that can be adopted later in Milestone 4 when connecting to permanent device storage (SQLite or `shared_preferences`).

---

## Service Architecture Diagrams

### 1. `TaskService` Diagram
*Manages task lifecycle and status transitions (`todo` ↔ `done`). `Task` inherits common scheduling properties from `PlanItem`. Tasks do not award coins:*

```mermaid
classDiagram
    direction LR

    class TaskService {
        -List~Task~ tasks
        +createTask(title, priority, dueDate) Task
        +updateTask(id, changes) Task
        +deleteTask(id) void
        +completeTask(id) Task
        +uncompleteTask(id) Task
        +tasksForDate(date) List~Task~
        +tasksByFilter(filter) List~Task~
    }

    class PlanItem {
        <<abstract>>
        +String id
        +String title
        +Priority priority
        +DateTime createdAt
        +DateTime? get dueDate*
        +bool get isCompleted*
        +bool get isOverdue
    }

    class Task {
        +TaskStatus status
        +DateTime? dueDate
        +bool get isCompleted
        +copyWith() Task
    }

    PlanItem <|-- Task : inherits
    TaskService *-- "*" Task : tasks (in-memory)
```

---

### 2. `AssignmentService` Diagram
*Manages assignment lifecycle, subtask decomposition, cascade deletion, and independent subtask completion. `Assignment` inherits from `PlanItem`. Assignments do not award coins:*

```mermaid
classDiagram
    direction LR

    class AssignmentService {
        -List~Assignment~ assignments
        -List~Subtask~ subtasks
        +createAssignment(title, dueDate, priority, description) Assignment
        +updateAssignment(id, changes) Assignment
        +deleteAssignment(id) void
        +addSubtask(assignmentId, title) Subtask
        +toggleSubtask(assignmentId, subtaskId) Subtask
        +allSubtasksDone(assignmentId) bool
        +completeAssignment(id) Assignment
        +statusOf(assignment, now) AssignmentStatus
    }

    class PlanItem {
        <<abstract>>
        +String id
        +String title
        +Priority priority
        +DateTime createdAt
        +bool get isCompleted*
    }

    class Assignment {
        +String description
        +AssignmentStatus status
        +DateTime dueDate
        +List~Subtask~ subtasks
        +bool get isCompleted
        +double get progressRatio
        +bool get areAllSubtasksComplete
        +getStatus(DateTime now) AssignmentStatus
        +copyWith() Assignment
    }

    class Subtask {
        +String id
        +String title
        +TaskStatus status
    }

    PlanItem <|-- Assignment : inherits
    AssignmentService *-- "*" Assignment : assignments (in-memory)
    AssignmentService *-- "*" Subtask : subtasks
    Assignment "1" *-- "*" Subtask : owns (Composition)
```

---

### 3. `FocusService` Diagram
*Manages focus timer states (`running`, `paused`, `completed`, `cancelled`), sound ownership checks, and anti-farming coin reward claiming across `SessionType` (`focus`, `shortBreak`, `longBreak`). Associates polymorphically with any `PlanItem` (`Task` or `Assignment`):*

```mermaid
classDiagram
    direction LR

    class FocusService {
        -WalletService walletService
        -ShopService shopService
        -List~FocusSession~ sessions
        +List~FocusSession~ get sessions
        +startSession(plannedMinutes, type, targetPlanItemId, soundId, startedAt) FocusSession
        +pause(sessionId) FocusSession
        +resume(sessionId) FocusSession
        +completeSession(sessionId, actualSeconds, endedAt) FocusSession
        +cancelSession(sessionId, actualSeconds, endedAt) FocusSession
        +claimReward(sessionId, claimedAt) FocusSession
    }

    class FocusSession {
        +String id
        +SessionType type
        +int plannedSeconds
        +int actualSeconds
        +SessionStatus status
        +int coinsAwarded
        +bool isRewardClaimed
        +String? targetPlanItemId
        +String? soundId
        +DateTime startedAt
        +DateTime? endedAt
        +bool get isBreak
        +bool get isEnded
        +copyWith() FocusSession
    }

    class PlanItem {
        <<abstract>>
        +String id
        +String title
    }

    FocusService *-- "*" FocusSession : sessions (in-memory)
    FocusSession ..> "0..1" PlanItem : targets polymorphically
```

---

### 4. `WalletService` Diagram
*Sole authority for coin transactions, guaranteeing non-negative balance (`>= 0`) and an immutable append-only audit trail inside `Wallet`:*

```mermaid
classDiagram
    direction LR

    class WalletService {
        -Wallet wallet
        +int get balance
        +award(amount, type, sourceId, reason, awardedAt) void
        +spend(amount, sourceId, reason, spentAt) void
        +history() List~CoinTransaction~
    }

    class Wallet {
        +int balance
        +List~CoinTransaction~ history
        +copyWith() Wallet
    }

    class CoinTransaction {
        +String id
        +int amount
        +TransactionType type
        +String sourceId
        +String reason
        +DateTime createdAt
        +copyWith() CoinTransaction
    }

    WalletService *-- "1" Wallet : wallet
    Wallet "1" *-- "*" CoinTransaction : auditLog
```

---

### 5. `ShopService` Diagram
*Controls reward store purchases, inventory, and equipped customizations. `ShopItem` is an abstract base specialized by category subclasses (`ThemeItem`, `SoundItem`, `CompanionItem`):*

```mermaid
classDiagram
    direction LR

    class ShopService {
        -WalletService walletService
        -List~ShopItem~ catalog
        -Inventory inventory
        +Inventory get inventory
        +List~ShopItem~ get catalog
        +itemsByType(type) List~ShopItem~
        +isOwned(itemId) bool
        +purchase(itemId, purchasedTime) void
        +equip(itemId) void
    }

    class ShopItem {
        <<abstract>>
        +String id
        +String name
        +int price
        +String assetPath
        +bool isStarter
        +ShopItemType get type*
    }

    class ThemeItem {
        +ShopItemType get type = theme
    }

    class SoundItem {
        +ShopItemType get type = sound
    }

    class CompanionItem {
        +ShopItemType get type = companionAvatar
    }

    class Inventory {
        +Set~String~ ownedItemIds
        +String equippedThemeId
        +String equippedAvatarId
        +String equippedSoundId
        +isOwned(itemId) bool
        +copyWith() Inventory
    }

    ShopItem <|-- ThemeItem : inherits
    ShopItem <|-- SoundItem : inherits
    ShopItem <|-- CompanionItem : inherits

    ShopService *-- "*" ShopItem : catalog
    ShopService *-- "1" Inventory : inventory
    Inventory ..> "*" ShopItem : ownedItemIds
```

---

### 6. Full TaskStella Service Layer Architecture
*Shows all 5 services, the domain entities & abstract hierarchies they own, entity cross-references, and coordination with `WalletService`:*

```mermaid
classDiagram
    direction LR

    class TaskService {
        -List~Task~ tasks
        +createTask(title, priority, dueDate) Task
        +updateTask(id, changes) Task
        +deleteTask(id) void
        +completeTask(id) Task
        +uncompleteTask(id) Task
    }

    class AssignmentService {
        -List~Assignment~ assignments
        -List~Subtask~ subtasks
        +createAssignment(title, dueDate, priority, description) Assignment
        +deleteAssignment(id) void
        +addSubtask(assignmentId, title) Subtask
        +toggleSubtask(assignmentId, subtaskId) Subtask
        +completeAssignment(id) Assignment
    }

    class FocusService {
        -List~FocusSession~ sessions
        +startSession(plannedMinutes, type, targetPlanItemId, soundId, startedAt) FocusSession
        +pause(sessionId) FocusSession
        +resume(sessionId) FocusSession
        +completeSession(sessionId, actualSeconds, endedAt) FocusSession
        +cancelSession(sessionId, actualSeconds, endedAt) FocusSession
        +claimReward(sessionId, claimedAt) FocusSession
    }

    class WalletService {
        -Wallet wallet
        +int get balance
        +award(amount, type, sourceId, reason, awardedAt) void
        +spend(amount, sourceId, reason, spentAt) void
        +history() List~CoinTransaction~
    }

    class ShopService {
        -List~ShopItem~ catalog
        -Inventory inventory
        +itemsByType(type) List~ShopItem~
        +isOwned(itemId) bool
        +purchase(itemId, purchasedTime) void
        +equip(itemId) void
    }

    class PlanItem {
        <<abstract>>
        +String id
        +String title
        +Priority priority
        +TaskStatus status
        +DateTime createdAt
        +DateTime? get dueDate*
    }

    class Task {
        +DateTime? dueDate
    }

    class Assignment {
        +String description
        +DateTime dueDate
        +TaskStatus status
    }

    class Subtask {
        +String id
        +String title
        +TaskStatus status
    }

    class FocusSession {
        +String id
        +SessionType type
        +int plannedSeconds
        +int actualSeconds
        +SessionStatus status
        +int coinsAwarded
        +bool isRewardClaimed
        +String? targetPlanItemId
        +String? soundId
    }

    class CoinTransaction {
        +String id
        +int amount
        +TransactionType type
        +String sourceId
    }

    class ShopItem {
        <<abstract>>
        +String id
        +String name
        +int price
        +String assetPath
        +bool isStarter
    }

    PlanItem <|-- Task : inherits
    PlanItem <|-- Assignment : inherits

    TaskService *-- "*" Task : tasks (in-memory)
    AssignmentService *-- "*" Assignment : assignments (in-memory)
    AssignmentService *-- "*" Subtask : subtasks
    FocusService *-- "*" FocusSession : sessions (in-memory)
    WalletService *-- "*" CoinTransaction : transactions
    ShopService *-- "*" ShopItem : catalog

    Assignment "1" *-- "*" Subtask : owns (Composition)
    FocusSession ..> "0..1" PlanItem : targets (Association)

    FocusService ..> WalletService : award coins
    FocusService ..> ShopService : check sound ownership
    ShopService ..> WalletService : spend coins
```

---

### 7. Optional Repository Contracts (Future / M4 Storage Abstraction)
*Storing data in dedicated `Repository` classes is **completely optional** for Milestone 2. To keep Milestone 2 simple and testable, services can hold their in-memory data collections directly. When permanent storage is introduced in Milestone 4 (such as SQLite or `shared_preferences`), abstract repository contracts can be implemented to decouple storage from business logic:*

```mermaid
classDiagram
    direction TB

    class TaskRepository {
        <<abstract>>
        +findAll() List~Task~
        +findById(id) Task?
        +save(task) void
        +delete(id) void
    }

    class AssignmentRepository {
        <<abstract>>
        +findAll() List~Assignment~
        +findById(id) Assignment?
        +save(assignment) void
        +delete(id) void
    }

    class SessionRepository {
        <<abstract>>
        +findAll() List~FocusSession~
        +findById(id) FocusSession?
        +save(session) void
    }

    class WalletRepository {
        <<abstract>>
        +loadWallet() Wallet
        +saveWallet(wallet) void
        +addTransaction(tx) void
    }

    class InventoryRepository {
        <<abstract>>
        +loadInventory() Inventory
        +saveInventory(inventory) void
    }

    class InMemoryTaskRepository {
        -List~Task~ storage
    }
    class InMemoryAssignmentRepository {
        -List~Assignment~ storage
    }

    TaskRepository <|.. InMemoryTaskRepository : implements
    AssignmentRepository <|.. InMemoryAssignmentRepository : implements
```

---

## Coin Rules

| Ended | Formula | Rate |
|---|---|---|
| Completed (timer hit zero) | `actualSeconds ~/ 60` | 1 coin/min |
| Cancelled early | `actualSeconds ~/ 120` | 0.5 coin/min |
| Under 300s, either way | `0` | threshold |
| Break intervals | `0` | none |

> [!NOTE]
> - Rewards are claimed once per focus session (`rewardClaimed` lock).
> - Tasks, assignments, and subtasks award **0 coins** (completion is strictly for planner scheduling; no checkbox farming).

### Calculation Examples

| Focus Time | Ended | Formula | Coins Awarded | Notes |
|---|---|---|---|---|
| **4m 30s** (`270s`) | Either way | `0` | **0 coins** | **Anti-farming threshold:** sessions under 300s award nothing. |
| **5 minutes** (`300s`) | Cancelled early | `300 ~/ 120` | **2 coins** | 4 minutes counted (2 × 2 min), 1 minute leftover dropped. |
| **9 minutes** (`540s`) | Cancelled early | `540 ~/ 120` | **4 coins** | 8 minutes counted (4 × 2 min), 1 minute leftover dropped. |
| **10 minutes** (`600s`) | Cancelled early | `600 ~/ 120` | **5 coins** | Exactly five 2-minute blocks. |
| **20 minutes** (`1200s`) | Cancelled early | `1200 ~/ 120` | **10 coins** | Exactly ten 2-minute blocks. |
| **25 minutes** (`1500s`) | Completed (timer hit zero) | `1500 ~/ 60` | **25 coins** | Full completion rate (1 coin/min) applies. |

---

## Service Operations & Business Logic

### 1. TaskService (Author: Tiek Chhunhour)

| Operation | Rules | Invalid Cases |
|---|---|---|
| `createTask(title, priority, dueDate?)` | Trims the title. Saves a new task with `status: TaskStatus.todo`. | Empty or whitespace title. |
| `updateTask(id, changes)` | Same title rules. Preserves status and created timestamp. | Unknown ID. Empty title. |
| `deleteTask(id)` | Removes the task from storage. | Unknown ID. |
| `completeTask(id)` | Sets status to `done`. Does not award coins (tasks do not claim rewards). | Unknown ID. |
| `uncompleteTask(id)` | Sets status back to `todo`. | Unknown ID. |
| `tasksForDate(date)` | Filters tasks due on given calendar date. | None. |
| `tasksByFilter(filter)` | Filters by priority or status. | None. |

---

### 2. AssignmentService (Author: Tiek Chhunhour)

| Operation | Rules | Invalid Cases |
|---|---|---|
| `createAssignment(title, dueDate, priority, {description})` | Saves an assignment with `status: TaskStatus.todo`. | Empty or whitespace title. |
| `updateAssignment(id, changes)` | Preserves every existing subtask and its completed state. | Unknown ID. Empty title. |
| `deleteAssignment(id)` **composition cascade** | Removes the assignment and all of its child subtasks simultaneously. | Unknown ID. |
| `addSubtask(assignmentId, title)` | Appends a new subtask (`status: TaskStatus.todo`) to the assignment. | Empty title. Unknown assignment ID. |
| `toggleSubtask(assignmentId, subtaskId)` | Flips subtask status between `todo` and `done`. Does not award coins (subtasks do not claim rewards). Completing all subtasks does **not** auto-complete the assignment. | Unknown assignment or subtask ID. |
| `allSubtasksDone(assignmentId)` | Returns true if there is at least one subtask and all are `done`. False if subtasks list is empty. | Unknown assignment ID. |
| `completeAssignment(id)` | Explicit student submission. Transitions status to `done`. Does not award coins (assignments do not claim rewards). | Unknown ID. |
| `statusOf(assignment, now)` | Returns `upcoming`, `inProgress`, `overdue`, or `completed`. | None. |
| `assignmentsByStatus(status, now)` | Filters assignments by their dynamic status. | None. |

---

### 3. FocusService (Author: Yeat David)

Focus mode is structured into typed Pomodoro sessions (`SessionType`: `focus`, `shortBreak`, `longBreak`). Students can claim coin rewards once upon completing a focus session (`isRewardClaimed: bool`), but not on break sessions, cancelled sessions, or from tasks/assignments.

Session State Lifecycle:
```text
            start
  (none) ─────────> running ──pause──> paused
                      │  ^              │
                      │  └───resume─────┘
          time ends / │
          finish early│            cancel (from running or paused)
                      v                 v
                  completed         cancelled (0 coins)
                      │
                 claimReward
                      v
             [isRewardClaimed: true]
```

| Operation | Rules | Invalid Cases |
|---|---|---|
| `startSession({required plannedMinutes, type = SessionType.focus, targetPlanItemId?, soundId?, startedAt?})` | Creates a running `FocusSession` (`plannedSeconds = plannedMinutes * 60`). Validates `soundId` is owned via `ShopService.isOwned` if provided. Rejects if another non-ended session is active. | `plannedMinutes <= 0` (`ArgumentError`). Sound not owned (`ArgumentError`). Another active session exists (`StateError`). |
| `pause({required sessionId})` | Transitions `running` $\rightarrow$ `paused` via immutable `copyWith` + `_replace`. Paused time does not count toward focus duration. | Unknown `sessionId` (`ArgumentError`). Not in `running` state (`StateError`). |
| `resume({required sessionId})` | Transitions `paused` $\rightarrow$ `running`. | Unknown `sessionId` (`ArgumentError`). Not in `paused` state (`StateError`). |
| `completeSession({required sessionId, required actualSeconds, endedAt?})` | Transitions to `completed`, records `actualSeconds` and `endedAt`. Focus sessions remain eligible for one-time reward claim (`isRewardClaimed: false`). | Unknown `sessionId` (`ArgumentError`). Session already ended (`StateError`). `actualSeconds <= 0` (`ArgumentError`). |
| `cancelSession({required sessionId, actualSeconds = 0, endedAt?})` | Transitions to `cancelled` from `running` or `paused` with `coinsAwarded = 0`. | Unknown `sessionId` (`ArgumentError`). Session already ended (`StateError`). `actualSeconds < 0` (`ArgumentError`). |
| `claimReward({required sessionId, claimedAt?})` **multi-entity** | Verifies session is `completed`, `!isBreak`, and `!isRewardClaimed`. Awards `actualSeconds ~/ 60` (`1` coin/min) when `actualSeconds >= plannedSeconds`, `actualSeconds ~/ 120` (`0.5` coin/min) when finished early (`>= 300s`), and `0` when `< 300s`. Calls `WalletService.award(...)` when `coins > 0` and locks `isRewardClaimed = true`. | Unknown `sessionId` (`ArgumentError`). Break session (`StateError`). Already claimed (`StateError`). Not `completed` (`StateError`). |

---

### 4. WalletService (Author: Yeat David)

| Operation | Rules | Invalid Cases |
|---|---|---|
| `balance` (getter) | Returns verified current coin balance from `_wallet.balance`. Guaranteed $\ge 0$. | None. |
| `award({required amount, required type, required sourceId, required reason, awardedAt?})` **multi-entity** | Adds coins to `_wallet` and appends a positive immutable `CoinTransaction`. Rejects duplicate reward for the same `(type, sourceId)`. | `amount <= 0`, blank `sourceId` or `reason` (`ArgumentError`). Duplicate `(type, sourceId)` (`StateError`). |
| `spend({required amount, required sourceId, required reason, spentAt?})` **multi-entity** | Deducts coins and appends a negative `CoinTransaction` (`-amount`, `TransactionType.purchase`). Verifies sufficient balance before any state update. | `amount <= 0`, blank `sourceId` or `reason` (`ArgumentError`). `amount > balance` (`StateError`): rejected, balance unchanged. |
| `history()` | Returns an unmodifiable `List<CoinTransaction>` in reverse chronological order (newest first). | None. |

---

### 5. ShopService (Author: Yeat David)

| Operation | Rules | Invalid Cases |
|---|---|---|
| `itemsByType({required type})` | Returns an unmodifiable list of catalog items filtered by `ShopItemType` (`theme`, `sound`, `companionAvatar`). | None. |
| `isOwned({required itemId})` | Returns `true` if item is a starter item (`isStarter == true`) or in `_inventory.ownedItemIds`. Safely returns `false` for unknown IDs without throwing. | None. |
| `purchase({required itemId, purchasedTime?})` **multi-entity** | Verifies item exists in catalog, checks `!isOwned(itemId)` (blocks duplicate & starter purchases), debits via `WalletService.spend(...)` **before** adding `itemId` to `_inventory.ownedItemIds`. Atomic. | Unknown `itemId` (`ArgumentError`). Item already owned or starter (`StateError`). Insufficient balance (`StateError`): nothing deducted, item not acquired. |
| `equip({required itemId})` | Equips an owned item, updating `equippedThemeId`, `equippedAvatarId`, or `equippedSoundId` via exhaustive `switch (item.type)`. | Unknown `itemId` or item not owned (`ArgumentError`). |

---

## Rules Summary & Validation Guardrails

| Rule | Where Enforced |
|---|---|
| Blank or whitespace titles rejected | `TaskService.createTask`, `AssignmentService.createAssignment`, `Subtask` constructor |
| Tasks and assignments do not award coins | Tasks and assignments track planner status only; `isRewardClaimed` is not allowed on tasks/assignments (prevents checkbox farming) |
| A completed focus session can only be claimed once | `isRewardClaimed` flag on `FocusSession` plus `WalletService` duplicate `(type, sourceId)` check |
| Break sessions do not earn coins | `FocusSession.isBreak` (`shortBreak` / `longBreak`) rejected in `FocusService.claimReward` |
| Completing all subtasks does not auto-complete assignment | `AssignmentService.toggleSubtask` leaves assignment open for review |
| Editing an assignment preserves existing subtasks | `AssignmentService.updateAssignment` preserves subtask list |
| Deleting an assignment cascade-deletes all subtasks | `AssignmentService.deleteAssignment` (Composition rule) |
| Focus duration must be positive | `FocusService.startSession`, `FocusSession` constructor assert (`plannedSeconds > 0`) |
| Sessions under 300s earn 0 coins; cancelled sessions earn 0 coins | `FocusService.claimReward` (`minRewardSeconds = 300`), `FocusService.cancelSession` |
| Not enough coins: rejected with zero state change | `WalletService.spend`, `ShopService.purchase` (atomic order) |
| Balance can never be negative | `WalletService.spend` balance check + `Wallet` assertion `balance >= 0` |
| Owned items cannot be bought twice | `ShopService.purchase` checks `!inventory.isOwned(itemId)` |
| Free starter items always owned | `ShopItem.isStarter`, `Inventory.isOwned` |
