# 03 Domain Model

The domain model is the set of entities the app works with. The course asks for **at least 4 meaningful entities with meaningful relationships**. TaskStella models 8 core domain entities for Milestone 2 covering all four user stories (US-01 through US-04).

## Priority of Entities

| Priority | Entities | Why |
|---|---|---|
| **Core (Milestone 2)** | PlanItem (Abstract), Task, Assignment, Subtask, FocusSession, Wallet, CoinTransaction, ShopItem (Abstract: ThemeItem, SoundItem, CompanionItem), Inventory | Cover all four core user stories (US-01 to US-04) with comprehensive OOP modeling (Inheritance, Composition, Aggregation, Association) |
| **Later / Future Scope (Milestone 3)** | Course, Note, ScheduleBlock, UserProfile | Optional future enhancements per `README.md` |

## Relationships & UML Class Diagram

> **Reading the Diagram:** Stored fields (including owned lists and reference IDs) are in the **top (fields)** compartment; getters and methods (written with `()`, and `*` for abstract) are in the **bottom (behaviors)** compartment.

```mermaid
classDiagram
    direction TB

    %% ===== ENUMERATIONS =====
    class Priority {
        <<enumeration>>
        low
        medium
        high
    }
    class TaskStatus {
        <<enumeration>>
        todo
        inProgress
        done
    }
    class AssignmentStatus {
        <<enumeration>>
        upcoming
        inProgress
        overdue
        completed
    }
    class SessionType {
        <<enumeration>>
        focus
        shortBreak
        longBreak
    }
    class SessionStatus {
        <<enumeration>>
        running
        paused
        completed
        cancelled
    }
    class TransactionType {
        <<enumeration>>
        focusReward
        purchase
    }
    class ShopItemType {
        <<enumeration>>
        theme
        sound
        companionAvatar
    }

    %% ===== PLANNING =====
    class PlanItem {
        <<abstract>>
        +String id
        +String title
        +Priority priority
        +DateTime createdAt
        +DateTime? startDate
        +getDueDate()* DateTime?
        +isCompleted()* bool
        +isOverdue(DateTime now) bool
    }
    class Task {
        +TaskStatus status
        +DateTime? dueDate
        +DateTime? completedAt
        +isCompleted() bool
    }
    class Assignment {
        +String? description
        +AssignmentStatus status
        +DateTime dueDate
        +List~Subtask~ subtasks
        +String? courseId
        +progressRatio() double
        +areAllSubtasksComplete() bool
        +isCompleted() bool
        +statusAt(DateTime now) AssignmentStatus
    }
    class Subtask {
        +String id
        +String title
        +TaskStatus status
        +isCompleted() bool
    }
    class Course {
        +String id
        +String name
    }

    %% ===== FOCUS (POMODORO) =====
    class PomodoroConfig {
        +int focusMin = 25
        +int shortBreakMin = 5
        +int longBreakMin = 15
        +int focusBeforeLongBreak = 4
    }
    class PomodoroCycle {
        +PomodoroConfig config
        +int completedFocus
        +next(SessionType justFinished) SessionType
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
        +isBreak() bool
        +isEnded() bool
    }

    %% ===== REWARDS =====
    class RewardDecision {
        +int coins
        +String reason
    }
    class RewardPolicy {
        +int thresholdSeconds = 300
        +int dailyCap = 200
        +int maxBackgroundSeconds = 60
        +evaluate(FocusSession s, int coinsEarnedToday) RewardDecision
    }
    class RewardService {
        +claim(String sessionId) int
    }
    class Wallet {
        +List~CoinTransaction~ history
        +int balance
    }
    class CoinTransaction {
        +String id
        +int amount
        +TransactionType type
        +String sourceId
        +String reason
        +DateTime createdAt
    }

    %% ===== SHOP =====
    class ShopItem {
        <<abstract>>
        +String id
        +String name
        +int price
        +String assetPath
        +bool isStarter
        +getType()* ShopItemType
    }
    class ThemeItem {
        +getType() ShopItemType
    }
    class SoundItem {
        +getType() ShopItemType
    }
    class CompanionItem {
        +getType() ShopItemType
    }
    class Inventory {
        +Set~String~ ownedItemIds
        +String equippedThemeId
        +String equippedAvatarId
        +String equippedSoundId
        +isOwned(String itemId) bool
    }

    %% ===== STRUCTURAL RELATIONSHIPS =====
    PlanItem <|-- Task
    PlanItem <|-- Assignment
    Assignment "1" *-- "*" Subtask : subtasks
    Assignment "*" --> "0..1" Course : belongs to

    ShopItem <|-- ThemeItem
    ShopItem <|-- SoundItem
    ShopItem <|-- CompanionItem

    PomodoroCycle --> PomodoroConfig : uses
    FocusSession "*" --> "0..1" PlanItem : targets
    FocusSession "*" --> "0..1" ShopItem : ambient sound

    RewardService ..> RewardPolicy : asks
    RewardService ..> FocusSession : reads
    RewardService ..> Wallet : appends transaction
    RewardPolicy ..> RewardDecision : returns

    Wallet "1" *-- "*" CoinTransaction : ledger
    CoinTransaction ..> FocusSession : reward source
    CoinTransaction ..> ShopItem : purchase source
    Inventory "1" o-- "*" ShopItem : owns

    %% ===== ENUM USAGE =====
    PlanItem ..> Priority : priority
    Task ..> TaskStatus : status
    Subtask ..> TaskStatus : status
    Assignment ..> AssignmentStatus : status / statusAt()
    PomodoroCycle ..> SessionType : next()
    FocusSession ..> SessionType : type
    FocusSession ..> SessionStatus : status
    CoinTransaction ..> TransactionType : type
    ShopItem ..> ShopItemType : getType()
```
### Relationship Breakdown

| Relationship | Type | Multiplicity | Description |
|---|---|---|---|
| **`PlanItem` <\|-- `Task`, `Assignment`** | **Inheritance (`<\|--`)** | `1` to `*` | `PlanItem` is an abstract base providing unified scheduling attributes (`id`, `title`, `priority`, `createdAt`, `startDate`, `dueDate`, `isCompleted`, `isOverdue`). Subclasses specialize status (`TaskStatus` vs. `AssignmentStatus`), optional vs. mandatory deadlines, and subtask decomposition. |
| **`ShopItem` <\|-- `ThemeItem`, `SoundItem`, `CompanionItem`** | **Inheritance (`<\|--`)** | `1` to `*` | `ShopItem` is an abstract base providing common store catalog properties (`id`, `name`, `price`, `assetPath`, `isStarter`). Subclasses specialize each catalog category type. |
| **`Assignment` → `Subtask`** | **Composition (`*--`)** | `1` to `*` | An `Assignment` directly owns its `subtasks`. Deleting an assignment cascade-deletes its subtasks. |
| **`Wallet` → `CoinTransaction`** | **Composition (`*--`)** | `1` to `*` | The wallet directly encapsulates its immutable audit history (`List<CoinTransaction>`). Balance mutations append permanent audit records. |
| **`Inventory` → `ShopItem`** | **Aggregation (`o--`)** | `1` to `*` | Inventory holds references to unlocked catalog item IDs (`Set<String> ownedItemIds`). Items exist independently in the static shop catalog. |
| **`FocusSession` → `PlanItem`** | **Association (`-->`)** | `*` to `0..1` | A timer session polymorphically targets any `PlanItem` (`Task` or `Assignment`) via `targetPlanItemId` for focus tracking. Targets exist independently. |
| **`FocusSession` → `Task` / `Assignment`** | **Association (`-->`)** | `*` to `0..1` | A timer session optionally targets a specific task or assignment ID for focus tracking. Targets exist independently. |

## Core Entities (Milestone 2)

All model classes are immutable (`final` fields) with `copyWith` methods and input assertion guards. Abstract classes define core contracts and shared business logic.

### PlanItem (Abstract Base - US-01 & US-02)

Abstract parent representing any schedulable academic or personal item in TaskStella. Eliminates code duplication, enables polymorphic agenda views (e.g. `List<PlanItem>` for today's agenda on Home screen), and allows `FocusSession` to target either a `Task` or an `Assignment` via a single reference.

| Field | Type | Rule |
|---|---|---|
| `id` | String | Unique |
| `title` | String | Not empty, not whitespace only |
| `priority` | Priority (`low`, `medium`, `high`) | Required, default `medium` |
| `createdAt` | DateTime | Auto-set on creation (`DateTime.now()`); immutable on edits, used for stable sorting (especially when `dueDate` is `null`) and audit history |
| `startDate` | DateTime, optional | Optional planned start date chosen by the user |
| `dueDate` (getter) | DateTime? | Abstract getter. Optional on `Task`, mandatory on `Assignment` |
| `isCompleted` (getter) | bool | Abstract getter. Implemented by subclasses based on their own status enum |

**Shared Domain Helpers (Computed Getters on `PlanItem` — not stored fields):**
- `bool get isCompleted` (abstract, overridden by `Task` and `Assignment`)
- `bool get isOverdue => dueDate != null && !isCompleted && DateTime.now().isAfter(dueDate!)` (derived from `dueDate` and `isCompleted`)

---

### Task (US-01) — Extends `PlanItem`

Standalone daily task/to-do item.

| Field | Type | Rule |
|---|---|---|
| *(inherited)* `id`, `title`, `priority`, `createdAt`, `startDate` | Inherited from `PlanItem` | See `PlanItem` rules |
| `status` | TaskStatus (`todo`, `inProgress`, `done`) | Lifecycle status, default `todo` |
| `dueDate` | DateTime, optional | Overrides abstract getter as an optional calendar deadline |

**Computed Getter:**
- `bool get isCompleted => status == TaskStatus.done`

---

### Assignment (US-02) — Extends `PlanItem`

Major academic coursework with subtasks and a strict deadline.

| Field | Type | Rule |
|---|---|---|
| *(inherited)* `id`, `title`, `priority`, `createdAt`, `startDate` | Inherited from `PlanItem` | See `PlanItem` rules |
| `status` | AssignmentStatus (`upcoming`, `inProgress`, `overdue`, `completed`) | Assignment lifecycle status, default `upcoming` |
| `dueDate` | DateTime | Required submission deadline (overrides abstract getter as non-nullable) |
| `description` | String, optional | Free-form coursework details |
| `subtasks` | List of Subtask | Preserved on assignment edit; cascade-deleted on assignment delete |

**Computed Getter:**
- `bool get isCompleted => status == AssignmentStatus.completed`

**Derived Status** (`getStatus(DateTime now)`):

| Status | Condition |
|---|---|
| `completed` | `status == AssignmentStatus.completed` |
| `overdue` | not completed and `now.isAfter(dueDate)` |
| `inProgress` | `status == AssignmentStatus.inProgress` or `progressRatio > 0` |
| `upcoming` | not completed and `dueDate` is now or in the future |

**Assignment Helpers:**
- `double get progressRatio`: Returns ratio of completed subtasks (`0.0` if subtasks empty)
- `bool get areAllSubtasksComplete`: `subtasks.isNotEmpty && subtasks.every((s) => s.isCompleted)`

---

### Subtask (US-02)

| Field | Type | Rule |
|---|---|---|
| `id` | String | Unique |
| `title` | String | Not empty, not whitespace only |
| `status` | TaskStatus | Lifecycle status (`todo`, `inProgress`, `done`), default `todo` |

**Computed Getter:**
- `bool get isCompleted => status == TaskStatus.done` (derived from `status`, not a stored field)

---

### FocusSession (US-03)

| Field | Type | Rule |
|---|---|---|
| `id` | String | Unique, auto-generated UUID (`_uuid.v4()`), preserved on `copyWith` |
| `type` | SessionType (`focus`, `shortBreak`, `longBreak`) | Default `SessionType.focus` |
| `plannedSeconds` | int | Must be `> 0` (e.g., `1500` for 25-min focus, `300` for 5-min short break) |
| `actualSeconds` | int | Default `0`, must be `>= 0`; pauses excluded |
| `status` | SessionStatus (`running`, `paused`, `completed`, `cancelled`) | Default `SessionStatus.running`; see state diagram in [04-services-and-rules.md](04-services-and-rules.md#3-focusservice-author-yeat-david) |
| `coinsAwarded` | int | Default `0`, must be `>= 0` |
| `isRewardClaimed` | bool | Default `false`. Locked to `true` once claimed via `FocusService.claimReward`; prevents duplicate claims |
| `targetPlanItemId` | String, optional | Polymorphic reference to any target `PlanItem` (`Task` or `Assignment`) |
| `soundId` | String, optional | Must reference an owned `SoundItem` (validated via `ShopService.isOwned`) |
| `startedAt` | DateTime | Timestamp when session started (defaults to `DateTime.now()`) |
| `endedAt` | DateTime, optional | Timestamp when session completed or cancelled |

**Computed Getters (not stored fields):**
- `bool get isBreak => type != SessionType.focus`
- `bool get isEnded => status == SessionStatus.completed || status == SessionStatus.cancelled`

---

### Wallet and CoinTransaction (US-04)

| Wallet Field | Type | Rule |
|---|---|---|
| `balance` | int | Default `0`, mathematically guaranteed `>= 0` via constructor assert |
| `history` | List of CoinTransaction | Immutable audit trail wrapped with `List.unmodifiable(...)` |

| CoinTransaction Field | Type | Rule |
|---|---|---|
| `id` | String | Unique, auto-generated UUID (`_uuid.v4()`), preserved on `copyWith` |
| `amount` | int | Non-zero (`assert(amount != 0)`); positive for earning, negative for spending |
| `type` | TransactionType (`focusReward`, `purchase`) | Category of transaction |
| `sourceId` | String | Non-empty ID of session or shop item |
| `reason` | String | Non-empty human-readable audit description |
| `createdAt` | DateTime | Timestamp of transaction (defaults to `DateTime.now()`) |

---

### ShopItem (Abstract Base - US-04) & Subclasses

Abstract base for all items available in the reward shop. Each concrete subclass lives in its own file under `lib/model/` and specializes its category type:
- **`ThemeItem extends ShopItem`** (`theme_item.dart`): Visual background themes (`type = ShopItemType.theme`)
- **`SoundItem extends ShopItem`** (`sound_item.dart`): Ambient audio soundscapes (`type = ShopItemType.sound`)
- **`CompanionItem extends ShopItem`** (`companion_item.dart`): Companion mascot avatar customizations (`type = ShopItemType.companionAvatar`)

| Field | Type | Rule |
|---|---|---|
| `id` | String | Unique, auto-generated UUID (`_uuid.v4()`) |
| `name` | String | Not empty, not whitespace only |
| `type` (getter) | ShopItemType (`theme`, `sound`, `companionAvatar`) | Abstract getter overridden by concrete subclass |
| `price` | int | Must be `>= 0` |
| `assetPath` | String | Non-empty bundled asset path |
| `isStarter` | bool | Default `false`; starter items are free and always owned |

---

### Inventory (US-04)

| Field | Type | Rule |
|---|---|---|
| `ownedItemIds` | Set of String | Unmodifiable set (`Set.unmodifiable(...)`) of unlocked item IDs |
| `equippedThemeId` | String | Default `''`; ID of currently active theme |
| `equippedAvatarId` | String | Default `''`; ID of currently active companion avatar |
| `equippedSoundId` | String | Default `''`; ID of currently active background sound |

**Helper:**
- `bool isOwned(String itemId) => ownedItemIds.contains(itemId)` (combined with `item.isStarter` inside `ShopService.isOwned`)

---

## Later / Future Scope (Milestone 3 per README.md)

- **Course:** `id`, `name`, `colorKey`, `createdAt`. Groups tasks and assignments once the core planner is delivered.
- **Note:** `id`, `title`, `body`, optional link to assignment, `updatedAt`.
- **ScheduleBlock:** `id`, `title`, `start`, `end`, `repeat`.
- **UserProfile:** `displayName`, `streakCount`, `onboardingCompleted`.
