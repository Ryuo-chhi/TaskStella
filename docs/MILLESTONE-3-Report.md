# CAMBODIA ACADEMY OF DIGITAL TECHNOLOGY (CADT)
## Institute of Digital Technology (IDT) — Mobile Development Term 1 (Gen 11)
# Project Milestone 3 Report: UI Specification & App Widgets

| Field | Details |
|---|---|
| **Project Title** | **TaskStella** — Gamified Offline Study Planner for Students |
| **Milestone** | Milestone 3: UI Specification (User Flows & Wireframes) & Flutter Widget Architecture |
| **Team** | Team 12 |
| **Member A** | **Tiek Chhunhour** — `HomeScreen`, `PlannerTasksScreen`, `AddEditTaskScreen`, `AssignmentsScreen`, `AssignmentDetailScreen`, `AddEditAssignmentScreen`, and shared planner/layout widgets |
| **Member B** | **Yeat David** — `FocusSetupScreen`, `FocusTimerScreen`, `SessionCompleteScreen`, `ShopScreen`, `PurchaseSheet`, `MyCollectionScreen`, and shared focus/shop widgets |
| **Architecture Constraint** | 100% Offline, Layered Architecture (Pure Dart Services + Flutter UI), Built-in State Management Only (`StatelessWidget`, `StatefulWidget`, `setState`, Callbacks, `Navigator`) |

---

## Overview

Building on Milestone 2's verified models and services (`lib/model/`, `lib/service/`), this Milestone 3 report defines TaskStella's **UI Specification** (user flows, low-fidelity wireframes, wireframe flows) and **Flutter Widget Architecture** (screen decompositions and shared reusable widgets) prior to UI implementation.

---

# 1. UI Specification

## 1.1 User Flows

Each user flow below corresponds to one core user story from Milestone 1 (`US-01` to `US-04`). Every diagram explicitly models the **start**, **screens**, **user actions**, **application decisions**, **end state**, and **at least one alternative or error path** derived from TaskStella's acceptance criteria and Milestone 2 service preconditions.

---

### US-01: Daily Task Management (`TaskService`)

> **User Story:** As a student, I want to create, filter, complete, and delete daily tasks so that I can organize my short-term study work clearly.

```mermaid
flowchart TD
    Start(["Start: Open Planner"]) --> S1["PlannerTasksScreen"]
    S1 -->|"Tap '+' FAB"| S2["AddEditTaskScreen"]
    S2 -->|"Enter title, priority, optional due date & tap 'Save Task'"| D1{"Title non-empty?"}
    D1 -->|"No (Error Path)"| E1["AddEditTaskScreen\n(Show inline error: 'Title cannot be empty')"]
    E1 -->|"Correct title & tap 'Save Task'"| D1
    D1 -->|"Yes"| A1["TaskService.createTask()"]
    A1 --> S1

    S1 -->|"Tap filter tab (All / Today / High / Done)"| S1
    S1 -->|"Tap task checkbox"| A2["TaskService.completeTask() / uncompleteTask()\n(0 coins awarded)"]
    A2 --> S1

    S1 -->|"Tap delete icon on task"| D2["ConfirmDialog\n('Delete this task?')"]
    D2 -->|"Tap 'Cancel' (Alternative Path)"| S1
    D2 -->|"Tap 'Delete'"| A3["TaskService.deleteTask()"]
    A3 --> End(["End: Task List Updated"])
```

#### Brief Description (US-01)
- **Main Flow:** From `PlannerTasksScreen`, the student creates a task on `AddEditTaskScreen` (title, priority, optional due date), then filters or toggles completion (`0` coins awarded).
- **Error / Alt Paths:** Blank titles show an inline error on `AddEditTaskScreen`; deleting a task requires `ConfirmDialog` approval.

---

### US-02: Assignment & Subtask Tracking (`AssignmentService`)

> **User Story:** As a student, I want to track assignments with deadlines and break them into subtasks so that I can monitor coursework progress step by step.

```mermaid
flowchart TD
    Start(["Start: Open Assignments"]) --> S1["AssignmentsScreen"]
    S1 -->|"Tap '+' FAB"| S2["AddEditAssignmentScreen"]
    S2 -->|"Enter title, due date, priority, description & tap 'Save Assignment'"| D1{"Title non-empty &\ndue date selected?"}
    D1 -->|"No (Error Path)"| E1["AddEditAssignmentScreen\n(Show inline validation error)"]
    E1 -->|"Fix inputs & tap 'Save Assignment'"| D1
    D1 -->|"Yes"| A1["AssignmentService.createAssignment()"]
    A1 --> S1

    S1 -->|"Tap an assignment card"| S3["AssignmentDetailScreen"]
    S3 -->|"Tap '+ Add Step' & submit title"| D2{"Subtask title\nnon-empty?"}
    D2 -->|"No (Error Path)"| E2["Show inline error:\n'Subtask title cannot be empty'"]
    E2 --> S3
    D2 -->|"Yes"| A2["AssignmentService.addSubtask()"]
    A2 --> S3

    S3 -->|"Toggle subtask checkbox"| A3["AssignmentService.toggleSubtask()\n(Updates progress bar, 0 coins)"]
    A3 --> D3{"All subtasks done?"}
    D3 -->|"No"| S3
    D3 -->|"Yes (Alternative Path)"| P1["Show banner:\n'All subtasks done. Mark assignment complete?'"]
    P1 -->|"Tap 'Mark Assignment Complete'"| A4["AssignmentService.completeAssignment()"]
    P1 -->|"Leave open for review"| S3
    A4 --> End(["End: Assignment Completed"])

    S3 -->|"Tap 'Delete Assignment'"| D4["ConfirmDialog\n('Delete assignment and all child subtasks?')"]
    D4 -->|"Tap 'Cancel'"| S3
    D4 -->|"Tap 'Delete'"| A5["AssignmentService.deleteAssignment()\n(Composition cascade delete)"]
    A5 --> S1
```

#### Brief Description (US-02)
- **Main Flow:** From `AssignmentsScreen`, the student creates an assignment with a required due date, then manages subtasks and tracks progress on `AssignmentDetailScreen`.
- **Error / Alt Paths:** Missing title/due date or blank subtask titles show inline errors; finishing all subtasks prompts explicit completion (never auto-completes); deleting opens a cascade-delete `ConfirmDialog`.

---

### US-03: Focus Mode & Coin Rewards (`FocusService` + `WalletService` + `ShopService`)

> **User Story:** As a student, I want to run distraction-free Pomodoro focus sessions with ambient sound and earn Star Coins upon completion so that I stay motivated to study.

```mermaid
flowchart TD
    Start(["Start: Open Focus Tab"]) --> S1["FocusSetupScreen"]
    S1 -->|"Select target PlanItem, duration, ambient sound"| D1{"Selected sound\nowned?"}
    D1 -->|"No (Error / Alternative Path)"| E1["Locked sound prompt:\n'Unlock this sound in Shop'"]
    E1 -->|"Tap 'Go to Shop'"| Shop["ShopScreen"]
    E1 -->|"Dismiss"| S1

    D1 -->|"Yes"| D2{"Duration > 0 min?"}
    D2 -->|"No (Error Path)"| E2["'Start focus' button disabled\n('Duration must be greater than 0')"]
    E2 --> S1
    D2 -->|"Yes & tap 'Start focus'"| A1["FocusService.startSession()"]
    A1 --> S2["FocusTimerScreen (Running)"]

    S2 -->|"Tap Pause / Resume"| S2
    S2 -->|"Tap 'Cancel session'"| D3["ConfirmDialog\n('Cancel session? Full reward will be lost.')"]
    D3 -->|"Tap 'Keep Focusing'"| S2
    D3 -->|"Tap 'Cancel Session' (Alternative Path)"| A2["FocusService.cancelSession()\n(0 coins awarded)"]
    A2 --> S1

    S2 -->|"Timer reaches 00:00"| A3["FocusService.completeSession()\n(Full rate: 1 coin/min)"]
    S2 -->|"Tap 'Finish early'"| D4{"Elapsed >= 300s\n(5 minutes)?"}
    D4 -->|"No (Anti-Farming Path)"| A4["Session ended early\n(0 coins: under 5 min threshold)"]
    D4 -->|"Yes (Partial Reward Path)"| A5["Session ended early\n(0.5 coin/min: actualSeconds ~/ 120)"]

    A3 --> S3["SessionCompleteScreen"]
    A4 --> S3
    A5 --> S3

    S3 -->|"Tap 'Claim Coins'"| A6["FocusService.claimReward()\n-> WalletService.award() (one-time lock)"]
    A6 --> End(["End: Coins Credited & Return Home"])
```

#### Brief Description (US-03)
- **Main Flow:** On `FocusSetupScreen`, the student picks a target item, duration, and owned sound, runs/pauses `FocusTimerScreen`, and claims Star Coins once on `SessionCompleteScreen` (`1` coin/min).
- **Error / Alt Paths:** Locked sounds prompt going to `ShopScreen`; duration `<= 0` disables Start; finishing early gives `0.5` coin/min if `>= 300s` (or `0` if `< 300s`); cancelling requires `ConfirmDialog` (`0` coins).

---

### US-04: Reward Shop, Wallet & Collection (`ShopService` + `WalletService`)

> **User Story:** As a student, I want to spend earned Star Coins on themes, ambient sounds, and companion avatars and equip them so that I can personalize my study environment.

```mermaid
flowchart TD
    Start(["Start: Open Shop Tab"]) --> S1["ShopScreen\n(Displays CoinChip balance & category tabs)"]
    S1 -->|"Switch tab (Themes / Sounds / Companions)"| S1
    S1 -->|"Tap an item card"| S2["PurchaseSheet"]

    S2 --> D1{"Already owned\nor starter item?"}
    D1 -->|"Yes (Alternative Path)"| A1["Display 'Owned' badge & 'Equip Now' button"]
    A1 -->|"Tap 'Equip Now'"| A2["ShopService.equip()"]
    A2 --> End1(["End: Customization Equipped"])

    D1 -->|"No"| D2{"Wallet balance >=\nitem price?"}
    D2 -->|"No (Error Path)"| E1["PurchaseSheet\n(Confirm button disabled:\n'Need X more coins')"]
    E1 -->|"Tap 'Cancel'"| S1

    D2 -->|"Yes & tap 'Confirm Purchase'"| A3["ShopService.purchase()\n-> WalletService.spend() + add to Inventory"]
    A3 --> S3["MyCollectionScreen"]
    S3 -->|"Tap 'Equip' on unlocked item"| A4["ShopService.equip()\n(Updates equipped theme/sound/avatar)"]
    A4 --> End2(["End: Item Owned & Equipped"])
```

#### Brief Description (US-04)
- **Main Flow:** On `ShopScreen`, the student browses Themes, Sounds, and Companions, confirms a purchase on `PurchaseSheet` (atomic coin deduction + unlock), and equips it on `MyCollectionScreen`.
- **Error / Alt Paths:** Owned/starter items show **Owned** / **Equip Now** instead of Buy; insufficient balance disables **Confirm Purchase**, shows missing coins, and changes nothing.

---

## 1.2 Low-Fidelity Wireframes

Each wireframe below represents the low-fidelity structural layout of every screen appearing in Section 1.1. Only basic geometric shapes, text labels, and core interactive elements (buttons, inputs, lists, dialogs, navigation) are shown—without final colors, photography, or styling. Screen names match Section 1.1 exactly.

---

### 1. `HomeScreen`
```text
+------------------------------------------+
|  TaskStella                 [ * 120 ]    |  <- ScreenHeader + CoinChip
+------------------------------------------+
|  +------------------------------------+  |
|  |       ( Companion Circle )         |  |  <- HeroCard (ThemeScene +
|  |   "Good afternoon, Student!"       |  |     CompanionView + Quick Start)
|  |   [     Start 25m Focus     ]      |  |
|  +------------------------------------+  |
|                                          |
|  Today's Tasks                 See all > |  <- SectionHeader
|  +------------------------------------+  |
|  | [ ] Read Ch. 4 Biology    [High]   |  |  <- TaskCard
|  | [x] Submit Lab Sheet      [Med]    |  |  <- TaskCard
|  +------------------------------------+  |
|                                          |
|  Upcoming Assignments          See all > |  <- SectionHeader
|  +------------------------------------+  |
|  | Mobile Dev M3 Report   [Upcoming]  |  |  <- AssignmentCard
|  | [========----] 2/3 subtasks        |  |     + ProgressBar
|  +------------------------------------+  |
+------------------------------------------+
| [Home] [Tasks] [Focus] [Assign] [Shop]   |  <- BottomNavBar
+------------------------------------------+
```
*Interactive elements:* Coin balance chip, Quick-start focus button, "See all" section links, task checkboxes, assignment cards, 5-tab bottom navigation bar.

---

### 2. `PlannerTasksScreen`
```text
+------------------------------------------+
|  Tasks                      [ * 120 ]    |  <- ScreenHeader + CoinChip
+------------------------------------------+
|  [ All ]  [ Today ]  [ High ]  [ Done ]  |  <- SegmentedTabs
+------------------------------------------+
|  +------------------------------------+  |
|  | [ ] Read Ch. 4 Biology    [High]   |  |  <- TaskCard
|  |     Due: Today, 4:00 PM      [Del] |  |
|  +------------------------------------+  |
|  +------------------------------------+  |
|  | [ ] Review Dart OOP       [Med]    |  |  <- TaskCard
|  |     No due date              [Del] |  |
|  +------------------------------------+  |
|                                          |
|  (Empty state when list is empty:        |
|   "No tasks yet. Add your first one.")   |
|                                    ( + ) |  <- FloatingAddButton
+------------------------------------------+
| [Home] [Tasks] [Focus] [Assign] [Shop]   |  <- BottomNavBar
+------------------------------------------+
```
*Interactive elements:* Filter tabs, task checkboxes, tap-to-edit cards, delete buttons (opening `ConfirmDialog`), floating `+` button, bottom navigation bar.

---

### 3. `AddEditTaskScreen`
```text
+------------------------------------------+
|  < Back       Add / Edit Task            |  <- AppBar
+------------------------------------------+
|  Task Title *                            |
|  +------------------------------------+  |
|  | Enter task title...                |  |  <- AppTextField
|  +------------------------------------+  |
|  ! Title cannot be empty   (error state) |  <- Inline validation error
|                                          |
|  Priority                                |
|  [ Low ]   [ * Medium ]   [ High ]       |  <- ChipSelector
|                                          |
|  Due Date (Optional)                     |
|  +------------------------------------+  |
|  | Select date & time             [v] |  |  <- DatePickerRow
|  +------------------------------------+  |
|                                          |
|  +------------------------------------+  |
|  |            Save Task               |  |  <- PrimaryButton
|  +------------------------------------+  |
|  [             Cancel                 ]  |  <- SecondaryButton
+------------------------------------------+
```
*Interactive elements:* Back button, title text input with inline error state, priority chip selector, optional date picker row, Save and Cancel buttons.

---

### 4. `AssignmentsScreen`
```text
+------------------------------------------+
|  Assignments                [ * 120 ]    |  <- ScreenHeader + CoinChip
+------------------------------------------+
|  [ All ] [ Upcoming ] [ In Prog ] [Done] |  <- SegmentedTabs
+------------------------------------------+
|  +------------------------------------+  |
|  | Mobile Dev M3 Report   [In Prog]   |  |  <- AssignmentCard
|  | Due: Dec 10  |  [High]             |  |
|  | [=========---] 3/4 subtasks        |  |  <- ProgressBar
|  +------------------------------------+  |
|  +------------------------------------+  |
|  | Database ERD Project   [Overdue]   |  |  <- AssignmentCard
|  | Due: Dec 01  |  [High]             |  |
|  | [===---------] 1/4 subtasks        |  |  <- ProgressBar
|  +------------------------------------+  |
|                                    ( + ) |  <- FloatingAddButton
+------------------------------------------+
| [Home] [Tasks] [Focus] [Assign] [Shop]   |  <- BottomNavBar
+------------------------------------------+
```
*Interactive elements:* Status filter tabs, assignment cards with progress bars, floating `+` button, bottom navigation bar.

---

### 5. `AddEditAssignmentScreen`
```text
+------------------------------------------+
|  < Back     Add / Edit Assignment        |  <- AppBar
+------------------------------------------+
|  Assignment Title *                      |
|  +------------------------------------+  |
|  | Enter assignment title...          |  |  <- AppTextField
|  +------------------------------------+  |
|  ! Title cannot be empty   (error state) |
|                                          |
|  Due Date *                              |
|  +------------------------------------+  |
|  | Dec 10, 2026 - 11:59 PM        [v] |  |  <- DatePickerRow
|  +------------------------------------+  |
|                                          |
|  Priority                                |
|  [ Low ]   [ Medium ]   [ * High ]       |  <- ChipSelector
|                                          |
|  Description (Optional)                  |
|  +------------------------------------+  |
|  | Notes / instructions...            |  |  <- AppTextField (multiline)
|  +------------------------------------+  |
|                                          |
|  +------------------------------------+  |
|  |          Save Assignment           |  |  <- PrimaryButton
|  +------------------------------------+  |
+------------------------------------------+
```
*Interactive elements:* Back button, title input, mandatory due date picker, priority chip selector, multiline description input, Save button.

---

### 6. `AssignmentDetailScreen`
```text
+------------------------------------------+
|  < Back    Assignment Detail      [Edit] |  <- AppBar
+------------------------------------------+
|  Mobile Dev M3 Report      [In Progress] |  <- StatusChip
|  Due: Dec 10, 2026  |  [High]            |  <- PriorityPill
|  [============] 100% (3/3 subtasks)      |  <- ProgressBar
|                                          |
|  +------------------------------------+  |
|  | All subtasks done. Mark complete?  |  |  <- Prompt Banner (Alt Path)
|  | [ Mark Assignment Complete ]       |  |
|  +------------------------------------+  |
|                                          |
|  Subtasks                  [+ Add Step]  |  <- SectionHeader
|  +------------------------------------+  |
|  | [x] Draw 4 user flows              |  |  <- SubtaskTile
|  | [x] Sketch low-fi wireframes       |  |  <- SubtaskTile
|  | [x] Write widget decomposition     |  |  <- SubtaskTile
|  +------------------------------------+  |
|                                          |
|  +------------------------------------+  |
|  |     Mark Assignment Complete       |  |  <- PrimaryButton
|  +------------------------------------+  |
|          [ Delete Assignment ]           |  <- DestructiveTextButton
+------------------------------------------+
```
*Interactive elements:* Back & Edit buttons, `+ Add Step` action, subtask checkboxes, explicit completion button, delete button (triggering cascade-delete `ConfirmDialog`).

---

### 7. `FocusSetupScreen`
```text
+------------------------------------------+
|  [x]          Focus Time            [x]  |  <- ScreenHeader
+------------------------------------------+
|  Focusing on                             |
|  +------------------------------------+  |
|  | ( ) Read chapter 4 of Biology [Med]|  |  <- PlanItemSelectorCard
|  |     Due today, 4:00 PM             |  |
|  +------------------------------------+  |
|  * Earn 25 coins for a full session      |
|                                          |
|  Duration                                |
|  +------------------------------------+  |
|  |             25 min                 |  |  <- DurationDisplay
|  |  [15m]  [* 25m]  [45m]  [60m]      |  |  <- ChipSelector
|  |  [Custom]                          |  |
|  +------------------------------------+  |
|                                          |
|  Ambient sound                           |
|  [None]  [* Rain]  [Cafe]  [Forest]      |  <- SoundChip list
|  [Ocean (Lock) *120] [White noise (Lock)]|
|                                          |
|  [ i ] Stay on this screen for full coins|  <- Anti-Farming Notice Banner
|                                          |
|  +------------------------------------+  |
|  |            Start focus             |  |  <- PrimaryButton
|  +------------------------------------+  |
+------------------------------------------+
```
*Interactive elements:* Close button, target `PlanItem` selector, preset & custom duration chips, owned/locked ambient sound chips, Start focus button (disabled if duration $\le 0$).

---

### 8. `FocusTimerScreen`
```text
+------------------------------------------+
|  [Active]            [Rain]        [x]   |  <- StatusChip + SoundChip
+------------------------------------------+
|          Read chapter 4 of Biology       |  <- Target PlanItem title
|                                          |
|              .-----------.               |
|             /             \              |
|            |     10:00     |             |  <- ProgressRing
|            |   remaining   |             |
|             \             /              |
|              '-----------'               |
|                                          |
|             (  Companion  )              |  <- CompanionView
|               studying...                |
|                                          |
|                 ( || )                   |  <- Pause / Resume Button
|                                          |
|  +------------------------------------+  |
|  |            Finish early            |  |  <- SecondaryButton
|  +------------------------------------+  |
|            [ Cancel session ]            |  <- DestructiveTextButton
+------------------------------------------+
```
*Interactive elements:* Ambient sound toggle chip, Pause/Resume circular button, Finish early button, Cancel session button (opening `ConfirmDialog`).

---

### 9. `SessionCompleteScreen`
```text
+------------------------------------------+
|             Session Complete             |  <- ScreenHeader
+------------------------------------------+
|                                          |
|            (   Companion   )             |  <- CompanionView
|             "Great focus!"               |
|                                          |
|  +------------------------------------+  |
|  |  Time Focused:   25 min 00 sec     |  |  <- SessionSummaryCard
|  |  Session Type:   Full Focus        |  |
|  |  Coins Earned:   +25 Star Coins    |  |  <- CoinChip
|  |  (or "0 coins: under 5 min rule")  |  |  <- Anti-farming note
|  +------------------------------------+  |
|                                          |
|  +------------------------------------+  |
|  |            Claim Coins             |  |  <- PrimaryButton
|  +------------------------------------+  |
|  [         Start 5m Break             ]  |  <- SecondaryButton
+------------------------------------------+
```
*Interactive elements:* Claim Coins button (locked after single claim), Start 5m Break button.

---

### 10. `ShopScreen`
```text
+------------------------------------------+
|  Reward Shop                [ * 120 ]    |  <- ScreenHeader + CoinChip
+------------------------------------------+
|  [ Themes ]  [ Sounds ]  [ Companions ]  |  <- SegmentedTabs
+------------------------------------------+
|  +----------------+  +----------------+  |
|  | [Theme Preview]|  | [Theme Preview]|  |  <- ShopItemCard Grid
|  | Default Light  |  | Cozy Night     |  |
|  | [   Owned   ]  |  | [   * 50    ]  |  |
|  +----------------+  +----------------+  |
|  +----------------+  +----------------+  |
|  | [Theme Preview]|  | [Theme Preview]|  |  <- ShopItemCard Grid
|  | Khmer New Year |  | Forest Study   |  |
|  | [   * 80    ]  |  | [   * 150   ]  |  |
|  +----------------+  +----------------+  |
|                                          |
|  [        View My Collection          ]  |  <- SecondaryButton
+------------------------------------------+
| [Home] [Tasks] [Focus] [Assign] [Shop]   |  <- BottomNavBar
+------------------------------------------+
```
*Interactive elements:* Category tabs, tappable item cards (opening `PurchaseSheet`), View My Collection button, bottom navigation bar.

---

### 11. `PurchaseSheet`
```text
+------------------------------------------+
|  ---------------- [  ] ----------------  |  <- SheetDragHandle
|           [  Item Preview  ]             |
|              Cozy Night                  |
|         Category: Theme  |  * 50         |  <- CoinChip
|                                          |
|  Current Balance:  * 120                 |
|  Balance After:    * 70                  |
|                                          |
|  (Insufficient Coins Error State:        |
|   "! Need 30 more coins to unlock"       |
|   [ Confirm Purchase (Disabled) ])       |
|                                          |
|  +------------------------------------+  |
|  |          Confirm Purchase          |  |  <- PrimaryButton
|  +------------------------------------+  |
|  [              Cancel                ]  |  <- SecondaryButton
+------------------------------------------+
```
*Interactive elements:* Drag handle, Confirm Purchase button (disabled when `balance < price`), Cancel button.

---

### 12. `MyCollectionScreen`
```text
+------------------------------------------+
|  < Back       My Collection              |  <- AppBar
+------------------------------------------+
|  [ Themes ]  [ Sounds ]  [ Companions ]  |  <- SegmentedTabs
+------------------------------------------+
|  +----------------+  +----------------+  |
|  | [Theme Preview]|  | [Theme Preview]|  |  <- CollectionItemCard
|  | Default Light  |  | Cozy Night     |  |
|  | [   Equip   ]  |  | [ * Equipped ] |  |
|  +----------------+  +----------------+  |
|                                          |
|  Active Loadout Summary                  |
|  Theme: Cozy Night | Sound: Soft Rain    |
|  Companion: Study Fox                    |
+------------------------------------------+
```
*Interactive elements:* Back button, category tabs, Equip / Equipped buttons on each unlocked item.

---

## 1.3 User Flows with Wireframes

The four diagrams below combine Sections 1.1 and 1.2 so each user story can be followed **screen by screen**. Every transition arrow is labeled with the **triggering user action**, and every **error or confirmation state** is displayed explicitly.

### Wireframe Flow — US-01 (Daily Task Management)
```text
+-----------------------+    Tap "+" FAB    +-------------------------+
| PlannerTasksScreen    | ----------------> | AddEditTaskScreen       |
| [All] [Today] [High]  |                   | Title: [              ] |
| [ ] Read Ch.4  [High] |                   | Priority: [L] [*M] [H]  |
|                 ( + ) |                   | [ Save Task ]           |
+-----------------------+                   +-------------------------+
      ^           |                            |                  |
      |           | Tap delete icon            | Tap "Save Task"  | Tap "Save Task"
      |           |                            | (valid title)    | (empty title)
      |           v                            |                  v
      |   +--------------------+               |    +---------------------------+
      |   | ConfirmDialog      |               |    | AddEditTaskScreen (Error) |
      |   | "Delete task?"     |               |    | Title: [                ] |
      |   | [Cancel] [Delete]  |               |    | ! Title cannot be empty   |
      |   +--------------------+               |    | [ Save Task ]             |
      |           |                            |    +---------------------------+
      +-----------+----------------------------+
        Tap "Delete" / "Cancel" / Valid Save
```

---

### Wireframe Flow — US-02 (Assignment & Subtask Tracking)
```text
+-----------------------+    Tap "+" FAB    +---------------------------+
| AssignmentsScreen     | ----------------> | AddEditAssignmentScreen   |
| [Upcoming] [In Prog]  |                   | Title: [                ] |
| Mobile Dev M3   [3/4] |                   | Due Date: [ Pick Date ]   |
|                 ( + ) |                   | [ Save Assignment ]       |
+-----------------------+                   +---------------------------+
      |           ^                            |                  |
      | Tap card  | Saved / Deleted            | Tap "Save"       | Tap "Save"
      v           |                            | (valid)          | (missing fields)
+---------------------------+                  v                  v
| AssignmentDetailScreen    |            (Back to List) +---------------------------+
| [====] 3/3 subtasks       |                           | AddEditAssignment (Error) |
| [x] Draw 4 user flows     |                           | ! Title & due date req.   |
| [x] Sketch wireframes     |                           +---------------------------+
| Banner: "All subtasks     |  Tap "Delete Assignment"  +---------------------------+
| done. Mark complete?"     | ------------------------> | ConfirmDialog             |
| [ Mark Complete ]         |                           | "Delete assignment &      |
| [ Delete Assignment ]     | <------------------------ |  all child subtasks?"     |
+---------------------------+        Tap "Cancel"       | [Cancel] [Delete]         |
                                                        +---------------------------+
```

---

### Wireframe Flow — US-03 (Focus Mode & Coin Rewards)
```text
+-------------------------+   Tap "Start focus"   +-------------------------+
| FocusSetupScreen        | --------------------> | FocusTimerScreen        |
| Target: Bio Ch.4        |   (dur>0, sound ok)   | [Active] [Rain]         |
| Duration: [*25m]        |                       |      ( 10:00 )          |
| Sound: [*Rain] [Ocn 🔒] |                       |   ( Companion )  ( || ) |
| [ Start focus ]         |                       | [ Finish early ]        |
+-------------------------+                       | [ Cancel session ]      |
     |               ^                            +-------------------------+
     | Tap locked    | Tap "Cancel Session"          |                   |
     | sound chip    | (0 coins)                     | Timer = 00:00 or  | Tap "Cancel
     v               |                               | "Finish early"    |  session"
+------------------+ |                               v                   v
| Locked Prompt    | |                       +-------------------+ +--------------------+
| "Unlock in Shop" | |                       | SessionComplete   | | ConfirmDialog      |
| [ Go to Shop ]   | |                       | Focused: 25m      | | "Full reward will  |
+------------------+ |                       | Coins: +25 (or 0  | |  be lost. Cancel?" |
                     +---------------------- | if < 5 min)       | | [Keep] [Cancel]    |
                       Tap "Claim Coins"     | [ Claim Coins ]   | +--------------------+
                                             +-------------------+
```

---

### Wireframe Flow — US-04 (Reward Shop, Wallet & Collection)
```text
+-------------------------+  Tap paid item   +---------------------------+
| ShopScreen     [* 120]  | ---------------> | PurchaseSheet (Valid)     |
| [Themes][Sounds][Comp.] |  (balance>=price)| Cozy Night  |  * 50       |
| [Default: Owned]        |                  | After purchase: * 70      |
| [Cozy Night: *50]       |                  | [ Confirm Purchase ]      |
| [Forest: *150]          |                  +---------------------------+
| [ View My Collection ]  |                     |
+-------------------------+                     | Tap "Confirm Purchase"
     |              |                           v
     | Tap item     | Tap "My Collection"   +---------------------------+
     | price > bal. |                       | MyCollectionScreen        |
     v              +---------------------> | [Themes][Sounds][Comp.]   |
+---------------------------+               | [Default] [Cozy Night]    |
| PurchaseSheet (Error)     |               | [ Equip ] [* Equipped]    |
| Forest Study  |  * 150    |               +---------------------------+
| ! Need 30 more coins      |
| [ Confirm (Disabled) ]    |
+---------------------------+
```

---

# 2. App Widgets

This section specifies how TaskStella's wireframes are decomposed into Flutter widgets. Following the course architecture rules, **no Flutter code is written here**; the architecture relies strictly on `StatelessWidget`, `StatefulWidget`, `setState`, callbacks, and `Navigator`, keeping all business logic inside `lib/service/`.

### State & Data Flow Principle
```text
Top-Level Screen (StatefulWidget)
 ├── Reads data from Milestone 2 services in initState()
 ├── Passes immutable model data + event callbacks down to child widgets
 └── On callback: calls Service -> catches errors -> calls setState() -> shows UI feedback
```

---

## 2.1 Screen Decomposition

Every screen has **one top-level `...Screen` widget** decomposed into single-responsibility sections (`...Section`, `...Header`, `...Footer`) and focused sub-widgets (`...Card`, `...Tile`, `...Button`, `...Chip`).

### 1. `HomeScreen` (`StatefulWidget` — refreshes tasks, assignments, and coin balance)
```text
HomeScreen (StatefulWidget)
├── ScreenHeader (title: "TaskStella", trailing: CoinChip)
├── SingleChildScrollView
│   ├── HeroCard
│   │   ├── ThemeScene (equipped background)
│   │   ├── CompanionView (equipped mascot)
│   │   └── PrimaryButton ("Start 25m Focus")
│   ├── TodayTasksSection
│   │   ├── SectionHeader (title: "Today's Tasks", action: "See all")
│   │   └── TaskCard (repeated, or EmptyState)
│   └── UpcomingAssignmentsSection
│       ├── SectionHeader (title: "Upcoming Assignments", action: "See all")
│       └── AssignmentCard (repeated, or EmptyState)
└── BottomNavBar (currentIndex: 0)
```

### 2. `PlannerTasksScreen` (`StatefulWidget` — manages active filter tab and task mutations)
```text
PlannerTasksScreen (StatefulWidget)
├── ScreenHeader (title: "Tasks", trailing: CoinChip)
├── SegmentedTabs (filters: All / Today / High / Done)
├── ListView
│   └── TaskCard (repeated for each task, or EmptyState)
│       ├── Checkbox
│       ├── PriorityPill
│       └── DeleteIconButton (triggers ConfirmDialog)
├── FloatingAddButton (opens AddEditTaskScreen)
└── BottomNavBar (currentIndex: 1)
```

### 3. `AddEditTaskScreen` (`StatefulWidget` — manages form controllers and inline validation error)
```text
AddEditTaskScreen (StatefulWidget)
├── AppBar (title: "Add Task" / "Edit Task")
├── TaskFormSection
│   ├── AppTextField (label: "Task Title", inline errorText)
│   ├── ChipSelector (Priority: Low / Medium / High)
│   └── DatePickerRow (optional Due Date)
└── FormActionFooter
    ├── PrimaryButton ("Save Task")
    └── SecondaryButton ("Cancel")
```

### 4. `AssignmentsScreen` (`StatefulWidget` — manages status filter tab and assignment list)
```text
AssignmentsScreen (StatefulWidget)
├── ScreenHeader (title: "Assignments", trailing: CoinChip)
├── SegmentedTabs (filters: All / Upcoming / In Progress / Overdue / Completed)
├── ListView
│   └── AssignmentCard (repeated for each assignment, or EmptyState)
│       ├── StatusChip
│       ├── PriorityPill
│       └── ProgressBar (subtask completion ratio)
├── FloatingAddButton (opens AddEditAssignmentScreen)
└── BottomNavBar (currentIndex: 3)
```

### 5. `AddEditAssignmentScreen` (`StatefulWidget` — manages form inputs and deadline validation)
```text
AddEditAssignmentScreen (StatefulWidget)
├── AppBar (title: "Add Assignment" / "Edit Assignment")
├── AssignmentFormSection
│   ├── AppTextField (label: "Assignment Title", inline errorText)
│   ├── DatePickerRow (required Due Date, inline errorText)
│   ├── ChipSelector (Priority: Low / Medium / High)
│   └── AppTextField (label: "Description", multiline)
└── PrimaryButton ("Save Assignment")
```

### 6. `AssignmentDetailScreen` (`StatefulWidget` — manages subtask additions, toggles, and completion)
```text
AssignmentDetailScreen (StatefulWidget)
├── AppBar (title: "Assignment Detail", action: EditButton)
├── AssignmentSummarySection
│   ├── StatusChip & PriorityPill
│   └── ProgressBar (subtask progress)
├── AllSubtasksDoneBanner (conditional: shown when all subtasks done & not completed)
├── SubtaskListSection
│   ├── SectionHeader (title: "Subtasks", action: "+ Add Step")
│   └── SubtaskTile (repeated for each subtask, or EmptyState)
└── AssignmentFooterSection
    ├── PrimaryButton ("Mark Assignment Complete")
    └── DestructiveTextButton ("Delete Assignment" -> ConfirmDialog)
```

### 7. `FocusSetupScreen` (`StatefulWidget` — manages selected target item, duration, and sound)
```text
FocusSetupScreen (StatefulWidget)
├── ScreenHeader (title: "Focus Time", close action)
├── FocusTargetSection
│   └── PlanItemSelectorCard (linked Task/Assignment + PriorityPill)
├── DurationPickerSection
│   ├── DurationDisplay ("25 min")
│   └── ChipSelector (15m / 25m / 45m / 60m / Custom)
├── AmbientSoundSection
│   └── Wrap
│       └── SoundChip (repeated for each SoundItem; lock + price if unowned)
├── AntiFarmingNoticeBanner ("Stay on this screen to earn full coins.")
└── PrimaryButton ("Start focus" — disabled if duration <= 0)
```

### 8. `FocusTimerScreen` (`StatefulWidget` — owns `Timer.periodic` and active session state)
```text
FocusTimerScreen (StatefulWidget)
├── ThemeScene (equipped background)
├── TimerTopBar
│   ├── StatusChip ("Active" / "Paused")
│   └── SoundChip (active sound toggle)
├── TimerBodySection
│   ├── TargetItemTitle
│   ├── ProgressRing (countdown MM:SS + circular progress)
│   └── CompanionView (equipped study mascot)
└── TimerControlsFooter
    ├── PauseResumeButton
    ├── SecondaryButton ("Finish early")
    └── DestructiveTextButton ("Cancel session" -> ConfirmDialog)
```

### 9. `SessionCompleteScreen` (`StatelessWidget` — displays completed session summary and claim action)
```text
SessionCompleteScreen (StatelessWidget)
├── ScreenHeader (title: "Session Complete")
├── CompanionView (celebration state)
├── SessionSummaryCard
│   ├── SummaryRow ("Time Focused")
│   ├── SummaryRow ("Session Type")
│   └── CoinChip (coins earned or 0-coin anti-farming explanation)
└── CompletionActionsFooter
    ├── PrimaryButton ("Claim Coins")
    └── SecondaryButton ("Start 5m Break")
```

### 10. `ShopScreen` (`StatefulWidget` — manages selected category tab and refreshes after purchase)
```text
ShopScreen (StatefulWidget)
├── ScreenHeader (title: "Reward Shop", trailing: CoinChip)
├── SegmentedTabs (Themes / Sounds / Companions)
├── GridView
│   └── ShopItemCard (repeated for each item in active ShopItemType)
│       ├── ItemPreviewBox
│       ├── ItemTitle
│       └── CoinChip (price) / OwnedBadge
├── SecondaryButton ("View My Collection")
└── BottomNavBar (currentIndex: 4)
```

### 11. `PurchaseSheet` (`StatelessWidget` — displays item purchase confirmation and balance check)
```text
PurchaseSheet (StatelessWidget)
├── SheetDragHandle
├── ItemPreviewHeader (preview, item name, category, CoinChip price)
├── BalanceBreakdownSection (current balance, post-purchase balance / missing coins error)
└── SheetActionButtons
    ├── PrimaryButton ("Confirm Purchase" — disabled if balance < price)
    └── SecondaryButton ("Cancel")
```

### 12. `MyCollectionScreen` (`StatefulWidget` — manages category filter and active equip updates)
```text
MyCollectionScreen (StatefulWidget)
├── AppBar (title: "My Collection")
├── SegmentedTabs (Themes / Sounds / Companions)
├── GridView
│   └── CollectionItemCard (repeated for owned & starter items)
│       ├── ItemPreviewBox
│       ├── ItemTitle
│       └── EquipButton ("Equip" / "Equipped")
└── ActiveLoadoutFooter (displays currently equipped theme, sound, and avatar)
```

---

## 2.2 Reusable Widgets

All reusable widgets are isolated in a dedicated shared folder (`lib/ui/widgets/`), completely separate from screen-specific widgets (`lib/ui/screens/`). Every widget listed below is reused across **2 or more screens** and consumes theme tokens rather than hard-coded colors.

### Planned UI Folder Structure
```text
lib/
└── ui/
    ├── widgets/                     <-- Shared reusable widgets (2+ screens)
    │   ├── screen_header.dart
    │   ├── section_header.dart
    │   ├── bottom_nav_bar.dart
    │   ├── segmented_tabs.dart
    │   ├── primary_button.dart
    │   ├── secondary_button.dart
    │   ├── destructive_text_button.dart
    │   ├── floating_add_button.dart
    │   ├── app_text_field.dart
    │   ├── date_picker_row.dart
    │   ├── chip_selector.dart
    │   ├── task_card.dart
    │   ├── assignment_card.dart
    │   ├── coin_chip.dart
    │   ├── priority_pill.dart
    │   ├── status_chip.dart
    │   ├── progress_bar.dart
    │   ├── empty_state.dart
    │   ├── confirm_dialog.dart
    │   ├── companion_view.dart
    │   ├── theme_scene.dart
    │   └── sound_chip.dart
    └── screens/                     <-- Screen-specific views and private sub-widgets
        ├── home/
        ├── planner/
        ├── assignments/
        ├── focus/
        └── shop/
```

### Reusable Widgets Specification Table

| Widget Name | Type | Used In (2+ Screens) | Parameters | Purpose |
|---|---|---|---|---|
| **`ScreenHeader`** | `StatelessWidget` | `HomeScreen`, `PlannerTasksScreen`, `AssignmentsScreen`, `FocusSetupScreen`, `SessionCompleteScreen`, `ShopScreen` | `title`, `trailing`, `onClose` | Consistent top screen title bar with optional trailing badge or close action |
| **`SectionHeader`** | `StatelessWidget` | `HomeScreen`, `AssignmentDetailScreen` | `title`, `actionLabel`, `onActionTap` | Section title with right-aligned action link (e.g., "See all", "+ Add Step") |
| **`BottomNavBar`** | `StatelessWidget` | `HomeScreen`, `PlannerTasksScreen`, `AssignmentsScreen`, `ShopScreen` | `currentIndex`, `onTabSelected` | Primary 5-tab navigation across Home, Tasks, Focus, Assignments, and Shop |
| **`SegmentedTabs`** | `StatelessWidget` | `PlannerTasksScreen`, `AssignmentsScreen`, `ShopScreen`, `MyCollectionScreen` | `tabs`, `selectedIndex`, `onSelected` | Category or status filter bar |
| **`PrimaryButton`** | `StatelessWidget` | `HomeScreen`, `AddEditTaskScreen`, `AddEditAssignmentScreen`, `AssignmentDetailScreen`, `FocusSetupScreen`, `SessionCompleteScreen`, `PurchaseSheet` | `label`, `onPressed`, `isEnabled` | Primary call-to-action button supporting disabled states |
| **`SecondaryButton`** | `StatelessWidget` | `AddEditTaskScreen`, `FocusTimerScreen`, `SessionCompleteScreen`, `ShopScreen`, `PurchaseSheet` | `label`, `onPressed` | Secondary action button (e.g., Cancel, Finish early, View My Collection) |
| **`DestructiveTextButton`** | `StatelessWidget` | `AssignmentDetailScreen`, `FocusTimerScreen` | `label`, `icon`, `onPressed` | High-risk action button (Delete Assignment, Cancel Session) |
| **`FloatingAddButton`** | `StatelessWidget` | `PlannerTasksScreen`, `AssignmentsScreen` | `tooltip`, `onPressed` | Standard floating `+` action button for creating tasks or assignments |
| **`AppTextField`** | `StatelessWidget` | `AddEditTaskScreen`, `AddEditAssignmentScreen`, `AssignmentDetailScreen` | `label`, `controller`, `hintText`, `errorText`, `maxLines` | Validated text input displaying inline error messages |
| **`DatePickerRow`** | `StatelessWidget` | `AddEditTaskScreen`, `AddEditAssignmentScreen` | `label`, `selectedDate`, `onDateChanged`, `errorText` | Standardized date/deadline selector row |
| **`ChipSelector`** | `StatelessWidget` | `AddEditTaskScreen`, `AddEditAssignmentScreen`, `FocusSetupScreen` | `options`, `selectedOption`, `onSelected` | Single-select chip group for Priority or Focus duration |
| **`TaskCard`** | `StatelessWidget` | `HomeScreen`, `PlannerTasksScreen` | `task`, `onToggle`, `onTap`, `onDelete` | Displays task summary, checkbox, priority pill, and delete action |
| **`AssignmentCard`** | `StatelessWidget` | `HomeScreen`, `AssignmentsScreen` | `assignment`, `status`, `onTap` | Displays assignment deadline, status chip, priority, and subtask progress bar |
| **`CoinChip`** | `StatelessWidget` | `HomeScreen`, `PlannerTasksScreen`, `AssignmentsScreen`, `SessionCompleteScreen`, `ShopScreen`, `PurchaseSheet` | `amount`, `showPlusSign` | Displays current Star Coin balance, item price, or session reward |
| **`PriorityPill`** | `StatelessWidget` | `HomeScreen`, `PlannerTasksScreen`, `AssignmentsScreen`, `AssignmentDetailScreen`, `FocusSetupScreen` | `priority` | Accessible priority indicator (icon + text label, never color alone) |
| **`StatusChip`** | `StatelessWidget` | `AssignmentsScreen`, `AssignmentDetailScreen`, `FocusTimerScreen` | `label`, `icon`, `variant` | Accessible status badge (Upcoming, In Progress, Overdue, Active, Paused) |
| **`ProgressBar`** | `StatelessWidget` | `HomeScreen`, `AssignmentsScreen`, `AssignmentDetailScreen` | `ratio`, `label` | Visualizes subtask completion progress (`0.0` to `1.0`) |
| **`EmptyState`** | `StatelessWidget` | `HomeScreen`, `PlannerTasksScreen`, `AssignmentsScreen`, `AssignmentDetailScreen` | `message`, `actionLabel`, `onAction` | Friendly placeholder with call-to-action when a list has no items |
| **`ConfirmDialog`** | `StatelessWidget` | `PlannerTasksScreen`, `AssignmentDetailScreen`, `FocusTimerScreen` | `title`, `message`, `confirmLabel`, `onConfirm` | Confirmation modal protecting destructive actions (delete / cancel session) |
| **`CompanionView`** | `StatelessWidget` | `HomeScreen`, `FocusTimerScreen`, `SessionCompleteScreen` | `avatarAssetPath`, `mood`, `size` | Renders the student's currently equipped companion mascot |
| **`ThemeScene`** | `StatelessWidget` | `HomeScreen`, `FocusTimerScreen`, `ShopScreen` | `themeAssetPath`, `child` | Renders the active equipped background theme behind screen content |
| **`SoundChip`** | `StatelessWidget` | `FocusSetupScreen`, `FocusTimerScreen` | `label`, `isSelected`, `isLocked`, `price`, `onTap` | Ambient audio selector chip displaying locked/price state when unowned |

---

# 3. Business-Rule-to-UI Traceability

To guarantee consistency between Milestone 2 (Model & Services) and Milestone 3 (UI & Widgets), every critical business rule is directly enforced in the UI specification:

| Milestone 2 Business Rule | Enforcing Service | Milestone 3 UI Behavior |
|---|---|---|
| Blank or whitespace titles rejected | `TaskService`, `AssignmentService` | `AppTextField` displays inline `errorText` on `AddEditTaskScreen` and `AddEditAssignmentScreen` |
| Tasks, assignments, and subtasks award `0` coins | `TaskService`, `AssignmentService` | Completing planner items updates status/progress only; no coin toast or reward button is shown |
| Completing all subtasks does not auto-complete assignment | `AssignmentService` | `AssignmentDetailScreen` displays `AllSubtasksDoneBanner` prompting explicit completion |
| Deleting an assignment cascade-deletes subtasks | `AssignmentService` | `ConfirmDialog` warns the user before confirming deletion |
| Focus duration must be $> 0$ & sound must be owned | `FocusService`, `ShopService` | `FocusSetupScreen` disables **Start focus** on invalid duration and marks unowned `SoundChip` items as locked |
| Sessions under `300s` award `0` coins; one-time claim lock | `FocusService`, `WalletService` | `SessionCompleteScreen` shows anti-farming notice when $< 300\text{s}$ and disables **Claim Coins** once claimed |
| Insufficient coins rejected with zero state change | `WalletService`, `ShopService` | `PurchaseSheet` disables **Confirm Purchase** and shows exact missing coin count |
| Owned & starter items cannot be purchased twice | `ShopService` | `ShopScreen` & `PurchaseSheet` display **Owned** / **Equip Now** instead of Buy |

---

## Conclusion

This report finalizes TaskStella's UI flows (`US-01` to `US-04`), 12 low-fidelity wireframes, widget decompositions, and shared reusable widgets (`lib/ui/widgets/`), preparing the team for Milestone 4 Flutter implementation using `StatefulWidget`, `setState`, callbacks, and `Navigator`.
