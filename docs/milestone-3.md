# CADT IDT — Mobile Development Term 1 (Gen 11)
# Project Milestone 3: UI Specification & App Widgets

**Project Name:** TaskStella  
**Team:** 12  
**Members & UI Ownership:**
- **Tiek Chhunhour (Member A):** `HomeScreen`, `PlannerTasksScreen`, `AddEditTaskScreen`, `AssignmentsScreen`, `AssignmentDetailScreen`, `AddEditAssignmentScreen`, and shared planner/layout widgets.
- **Yeat David (Member B):** `FocusSetupScreen`, `FocusTimerScreen`, `SessionCompleteScreen`, `ShopScreen`, `PurchaseSheet`, `MyCollectionScreen`, and shared focus/shop widgets.

---

# 1 – UI SPECIFICATION

This section describes **what the student sees and does** in TaskStella across all four core user stories (`US-01` to `US-04`) before writing any Flutter UI code. All screen names are consistent across user flows, low-fidelity wireframes, wireframe flows, and widget decompositions.

---

## 1.1 User Flows

### US-01: Daily Task Management (`TaskService`)
Covers creating, viewing, filtering, completing/uncompleting, and deleting standalone daily tasks.

```mermaid
flowchart TD
    Start(["Start: Open Planner"]) --> S1["PlannerTasksScreen"]
    S1 -->|"Tap '+' FAB"| S2["AddEditTaskScreen"]
    S2 -->|"Enter title, priority, optional due date & tap 'Save'"| D1{"Title non-empty?"}
    D1 -->|"No (Error Path)"| E1["AddEditTaskScreen\n(Show inline error: 'Title is required')"]
    E1 -->|"Correct title & tap 'Save'"| D1
    D1 -->|"Yes"| A1["TaskService.createTask()"]
    A1 --> S1

    S1 -->|"Tap filter chip (All / Today / High)"| S1
    S1 -->|"Tap task checkbox"| A2["TaskService.completeTask() / uncompleteTask()\n(0 coins awarded)"]
    A2 --> S1

    S1 -->|"Tap delete icon on task"| D2["ConfirmDialog\n('Delete this task?')"]
    D2 -->|"Tap 'Cancel' (Alt Path)"| S1
    D2 -->|"Tap 'Delete'"| A3["TaskService.deleteTask()"]
    A3 --> End(["End: Task List Updated"])
```

**Flow Description (US-01):**
- **Goal:** Let students quickly add, organize, complete, and remove standalone daily tasks without clutter.
- **Main Path:** From `PlannerTasksScreen`, the student taps the `+` button to open `AddEditTaskScreen`, enters a task title, selects a priority (`Low`, `Medium`, `High`), optionally picks a due date, and taps **Save**. Once validated by `TaskService.createTask()`, the app returns to `PlannerTasksScreen`, where the student can filter tasks (`All`, `Today`, `High`, `Done`) or tap checkboxes to toggle completion (0 coins awarded to prevent checkbox farming).
- **Alternative & Error Paths:**
  - *Empty / whitespace title (Error):* Submitting a blank title stays on `AddEditTaskScreen` and displays an inline error (`"Title is required"`) until corrected.
  - *Delete confirmation (Alternative):* Tapping the delete icon opens `ConfirmDialog`; tapping **Cancel** aborts safely, while **Delete** removes the task via `TaskService.deleteTask()`.

---

### US-02: Assignment & Subtask Tracking (`AssignmentService`)
Covers creating assignments with mandatory deadlines, adding/toggling subtasks, explicit completion (never auto-completed), and cascade deletion.

```mermaid
flowchart TD
    Start(["Start: Open Assignments"]) --> S1["AssignmentsScreen"]
    S1 -->|"Tap '+' FAB"| S2["AddEditAssignmentScreen"]
    S2 -->|"Enter title, due date, priority, description & tap 'Save'"| D1{"Title non-empty &\ndue date selected?"}
    D1 -->|"No (Error Path)"| E1["AddEditAssignmentScreen\n(Show inline validation error)"]
    E1 -->|"Fix fields & tap 'Save'"| D1
    D1 -->|"Yes"| A1["AssignmentService.createAssignment()"]
    A1 --> S1

    S1 -->|"Tap an assignment card"| S3["AssignmentDetailScreen"]
    S3 -->|"Tap '+ Add Subtask' & submit"| D2{"Subtask title\nnon-empty?"}
    D2 -->|"No (Error Path)"| E2["Show inline error:\n'Subtask title cannot be empty'"]
    E2 --> S3
    D2 -->|"Yes"| A2["AssignmentService.addSubtask()"]
    A2 --> S3

    S3 -->|"Toggle subtask checkbox"| A3["AssignmentService.toggleSubtask()\n(Updates progress bar, 0 coins)"]
    A3 --> D3{"All subtasks done?"}
    D3 -->|"No"| S3
    D3 -->|"Yes (Alt Path)"| P1["Show banner:\n'All subtasks done. Mark assignment complete?'"]
    P1 -->|"Tap 'Mark Complete'"| A4["AssignmentService.completeAssignment()"]
    P1 -->|"Keep open"| S3
    A4 --> End(["End: Assignment Completed"])

    S3 -->|"Tap 'Delete Assignment'"| D4["ConfirmDialog\n('Delete assignment and all subtasks?')"]
    D4 -->|"Tap 'Cancel'"| S3
    D4 -->|"Tap 'Delete'"| A5["AssignmentService.deleteAssignment()\n(Cascade-deletes subtasks)"]
    A5 --> S1
```

**Flow Description (US-02):**
- **Goal:** Let students break large coursework into actionable subtasks with a mandatory submission deadline and live progress tracking.
- **Main Path:** From `AssignmentsScreen`, the student taps `+` to open `AddEditAssignmentScreen`, enters a title, mandatory due date, priority, and optional description, and saves via `AssignmentService.createAssignment()`. Tapping an assignment opens `AssignmentDetailScreen`, where the student adds subtasks (`addSubtask`) and checks them off independently (`toggleSubtask`) while watching the progress bar update.
- **Alternative & Error Paths:**
  - *Missing title or due date (Error):* Invalid form inputs remain on `AddEditAssignmentScreen` with inline error messages; blank subtask titles are similarly rejected inline on `AssignmentDetailScreen`.
  - *All subtasks completed (Alternative):* Checking off the final subtask does **not** auto-complete the assignment; instead, a banner prompts `"All subtasks done. Mark assignment complete?"` so the student explicitly submits it (`completeAssignment`).
  - *Cascade deletion (Alternative):* Tapping **Delete Assignment** opens `ConfirmDialog` warning that all child subtasks will also be deleted; confirming invokes `AssignmentService.deleteAssignment()`.

---

### US-03: Focus Mode & Coin Rewards (`FocusService` + `WalletService` + `ShopService`)
Covers configuring a focus session, validating duration and sound ownership, running/pausing the timer, finishing early or cancelling, and claiming Star Coins once per focus session.

```mermaid
flowchart TD
    Start(["Start: Open Focus Tab"]) --> S1["FocusSetupScreen"]
    S1 -->|"Pick target Task/Assignment, duration, ambient sound"| D1{"Selected sound\nowned?"}
    D1 -->|"No (Error / Alt Path)"| E1["Locked sound chip tapped:\nShow 'Unlock in Shop' prompt"]
    E1 -->|"Tap 'Go to Shop'"| Shop["ShopScreen"]
    E1 -->|"Dismiss"| S1

    D1 -->|"Yes"| D2{"Duration > 0 min?"}
    D2 -->|"No (Error Path)"| E2["'Start focus' button disabled\n(Inline hint: 'Duration must be > 0')"]
    E2 --> S1
    D2 -->|"Yes & tap 'Start focus'"| A1["FocusService.startSession()"]
    A1 --> S2["FocusTimerScreen (Running)"]

    S2 -->|"Tap Pause / Resume"| S2
    S2 -->|"Tap 'Cancel session'"| D3["ConfirmDialog\n('Cancel session? Full reward will be lost.')"]
    D3 -->|"Tap 'Keep Focusing'"| S2
    D3 -->|"Tap 'Cancel Session' (Alt Path)"| A2["FocusService.cancelSession()\n(0 coins awarded)"]
    A2 --> S1

    S2 -->|"Timer hits 00:00"| A3["FocusService.completeSession()\n(Full rate: 1 coin/min)"]
    S2 -->|"Tap 'Finish early'"| D4{"Elapsed >= 300s\n(5 minutes)?"}
    D4 -->|"No (Anti-Farming Path)"| A4["End session early\n(0 coins: under 5 min threshold)"]
    D4 -->|"Yes (Partial Reward Path)"| A5["End session early\n(0.5 coin/min: actualSeconds ~/ 120)"]

    A3 --> S3["SessionCompleteScreen"]
    A4 --> S3
    A5 --> S3

    S3 -->|"Tap 'Claim Coins'"| A6["FocusService.claimReward()\n-> WalletService.award() (locked once)"]
    A6 --> End(["End: Balance Updated & Return Home"])
```

**Flow Description (US-03):**
- **Goal:** Guide students through distraction-free Pomodoro focus blocks with optional ambient sound and fair, anti-farming Star Coin rewards.
- **Main Path:** On `FocusSetupScreen`, the student optionally links a target `Task` or `Assignment`, selects a duration (e.g., 25 min), chooses an owned ambient sound, and taps **Start focus** (`FocusService.startSession()`). `FocusTimerScreen` runs the countdown with Pause/Resume controls. When the timer reaches `00:00`, `completeSession()` transitions to `SessionCompleteScreen`, where tapping **Claim Coins** calls `claimReward()` $\rightarrow$ `WalletService.award()` (`1` coin/min, locked via `isRewardClaimed`).
- **Alternative & Error Paths:**
  - *Locked ambient sound (Alternative/Error):* Tapping an unowned sound displays an `"Unlock in Shop"` prompt that can navigate directly to `ShopScreen`.
  - *Invalid duration $\le 0$ (Error):* The **Start focus** button stays disabled with an inline validation hint.
  - *Finish early (Alternative & Anti-Farming):* Ending before `00:00` awards `0.5` coin/min (`actualSeconds ~/ 120`) if elapsed time is $\ge 300\text{s}$ (5 min), or `0` coins if under `300s`.
  - *Cancel session (Alternative):* Tapping **Cancel session** opens `ConfirmDialog` warning that the full reward will be lost; confirming calls `cancelSession()` (`0` coins) and returns to `FocusSetupScreen`.

---

### US-04: Reward Shop, Wallet & Collection (`ShopService` + `WalletService`)
Covers browsing categorized shop items (Themes, Sounds, Companions), verifying coin balance and ownership, executing atomic purchases, and equipping owned customizations.

```mermaid
flowchart TD
    Start(["Start: Open Shop Tab"]) --> S1["ShopScreen\n(Shows CoinChip balance & category tabs)"]
    S1 -->|"Switch tab (Themes / Sounds / Companions)"| S1
    S1 -->|"Tap an item card"| S2["PurchaseSheet"]

    S2 --> D1{"Already owned\nor starter item?"}
    D1 -->|"Yes (Alt Path)"| A1["Show 'Owned' badge & 'Equip Now' button"]
    A1 -->|"Tap 'Equip Now'"| A2["ShopService.equip()"]
    A2 --> End1(["End: Customization Equipped"])

    D1 -->|"No"| D2{"Wallet balance >=\nitem price?"}
    D2 -->|"No (Error Path)"| E1["PurchaseSheet\n(Buy button disabled:\n'Need X more coins')"]
    E1 -->|"Tap 'Close'"| S1

    D2 -->|"Yes & tap 'Confirm Purchase'"| A3["ShopService.purchase()\n-> WalletService.spend() + add to Inventory"]
    A3 --> S3["MyCollectionScreen"]
    S3 -->|"Tap 'Equip' on unlocked item"| A4["ShopService.equip()\n(Updates equipped theme/sound/avatar)"]
    A4 --> End2(["End: Item Owned & Equipped"])
```

**Flow Description (US-04):**
- **Goal:** Motivate students by letting them spend earned Star Coins on themes, ambient sounds, and companion avatars, then equip them across the app.
- **Main Path:** On `ShopScreen`, the student checks their current `CoinChip` balance, switches category tabs (`Themes`, `Sounds`, `Companions`), and taps an unowned item to open `PurchaseSheet`. When balance covers the price, tapping **Confirm Purchase** executes `ShopService.purchase()` (atomically deducting coins via `WalletService.spend()` and adding the item to `Inventory`), then lets the student equip the unlocked item on `MyCollectionScreen` (`ShopService.equip()`).
- **Alternative & Error Paths:**
  - *Already owned or free starter item (Alternative):* Tapping an already owned item shows an **Owned** badge and an **Equip Now** button instead of a purchase button, preventing duplicate charges.
  - *Insufficient coins (Error):* If `balance < price`, `PurchaseSheet` disables **Confirm Purchase**, shows `"Need X more coins to unlock"`, and leaves both wallet balance and inventory completely unchanged.

---

## 1.2 Wireframes (Low-Fidelity)

All wireframes below use **basic layout shapes, text, and interactive controls only** (no final colors, images, or styling). Every wireframe uses the exact screen name from Section 1.1.

> **Note for PDF/Slide Submission:** You may keep these clean structural wireframes directly in the report or replace/supplement each box with exported low-fidelity grayscale Figma/Excalidraw frames using the exact same screen titles.

### 1. `HomeScreen`
```text
+------------------------------------------+
|  TaskStella                 [ * 120 ]    |  <- ScreenHeader + CoinChip
+------------------------------------------+
|  +------------------------------------+  |
|  |  [ Companion Circle ]              |  |  <- HeroCard (ThemeScene +
|  |  "Good afternoon, Student!"        |  |     CompanionView + Quick Start)
|  |  [  Start 25m Focus  ]             |  |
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

### 2. `PlannerTasksScreen`
```text
+------------------------------------------+
|  Tasks                      [ * 120 ]    |  <- ScreenHeader + CoinChip
+------------------------------------------+
|  [ All ]  [ Today ]  [ High ]  [ Done ]  |  <- Filter chips (SegmentedTabs)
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
|  (Empty state if none:                   |
|   "No tasks yet. Add your first one.")   |
|                                    ( + ) |  <- FloatingAddButton
+------------------------------------------+
| [Home] [Tasks] [Focus] [Assign] [Shop]   |  <- BottomNavBar
+------------------------------------------+
```

### 3. `AddEditTaskScreen` (Normal & Error State)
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
|  [           Cancel                   ]  |  <- SecondaryButton
+------------------------------------------+
```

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
|  | [===---------] 1/4 subtasks        |  |
|  +------------------------------------+  |
|                                    ( + ) |  <- FloatingAddButton
+------------------------------------------+
| [Home] [Tasks] [Focus] [Assign] [Shop]   |  <- BottomNavBar
+------------------------------------------+
```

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

### 7. `FocusSetupScreen`
```text
+------------------------------------------+
|  [x]          Focus Time            [x]  |  <- ScreenHeader
+------------------------------------------+
|  Focusing on                             |
|  +------------------------------------+  |
|  | ( ) Read chapter 4 of Biology [Med]|  |  <- PlanItem Selector Card
|  |     Due today, 4:00 PM             |  |
|  +------------------------------------+  |
|  * Earn 25 coins for a full session      |
|                                          |
|  Duration                                |
|  +------------------------------------+  |
|  |             25 min                 |  |  <- DurationPickerCard
|  |  [15m]  [* 25m]  [45m]  [60m]      |  |  <- ChipSelector
|  |  [Custom]                          |  |
|  +------------------------------------+  |
|                                          |
|  Ambient sound                           |
|  [None]  [* Rain]  [Cafe]  [Forest]      |  <- SoundChip list
|  [Ocean (Lock) *120] [White noise (Lock)]|
|                                          |
|  [ i ] Stay on this screen for full coins|  <- Info Banner
|                                          |
|  +------------------------------------+  |
|  |            Start focus             |  |  <- PrimaryButton
|  +------------------------------------+  |
+------------------------------------------+
```

### 8. `FocusTimerScreen`
```text
+------------------------------------------+
|  [Active]            [Rain]        [x]   |  <- Status badge + SoundChip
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

### 11. `PurchaseSheet` (Modal Bottom Sheet — Normal & Insufficient Coins State)
```text
+------------------------------------------+
|  ---------------- [  ] ----------------  |  <- Drag handle
|           [  Item Preview  ]             |
|              Cozy Night                  |
|         Category: Theme  |  * 50         |  <- Price CoinChip
|                                          |
|  Current Balance:  * 120                 |
|  Balance After:    * 70                  |
|                                          |
|  (If balance < price — Error State:      |
|   "! Need 30 more coins to unlock"       |
|   [ Confirm Purchase (Disabled) ])       |
|                                          |
|  +------------------------------------+  |
|  |          Confirm Purchase          |  |  <- PrimaryButton
|  +------------------------------------+  |
|  [              Cancel                ]  |  <- SecondaryButton
+------------------------------------------+
```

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

---

## 1.3 User Flows with Wireframes

Each diagram below combines Sections 1.1 and 1.2, replacing abstract screen boxes with compact wireframes and labeling every arrow with the **exact user action**, including **alternative and error screens**.

### Wireframe Flow — US-01 (Daily Task Management)
```text
+-----------------------+    Tap "+" FAB    +-------------------------+
| PlannerTasksScreen    | ----------------> | AddEditTaskScreen       |
| [All] [Today] [High]  |                   | Title: [              ] |
| [ ] Read Ch.4  [High] |                   | Priority: [L] [*M] [H]  |
|                 ( + ) |                   | [ Save Task ]           |
+-----------------------+                   +-------------------------+
      ^           |                            |                  |
      |           | Tap delete                 | Tap "Save"       | Tap "Save"
      |           |                            | (valid title)    | (empty title)
      |           v                            |                  v
      |   +--------------------+               |    +---------------------------+
      |   | ConfirmDialog      |               |    | AddEditTaskScreen (Error) |
      |   | "Delete task?"     |               |    | Title: [                ] |
      |   | [Cancel] [Delete]  |               |    | ! Title cannot be empty   |
      |   +--------------------+               |    | [ Save Task ]             |
      |           |                            |    +---------------------------+
      +-----------+----------------------------+
        Tap "Delete" / "Cancel" / Saved
```

---

### Wireframe Flow — US-02 (Assignment & Subtask Tracking)
```text
+-----------------------+  Tap "+" FAB      +---------------------------+
| AssignmentsScreen     | ----------------> | AddEditAssignmentScreen   |
| [Upcoming] [In Prog]  |                   | Title: [                ] |
| Mobile Dev M3   [3/4] |                   | Due Date: [ Pick Date ]   |
|                 ( + ) |                   | [ Save Assignment ]       |
+-----------------------+                   +---------------------------+
      |           ^                            |                  |
      | Tap card  | Saved / Deleted            | Valid            | Empty title
      v           |                            v                  v
+---------------------------+               (Back to      +---------------------------+
| AssignmentDetailScreen    |               List)         | AddEditAssignment (Error) |
| [====] 3/3 subtasks       |                             | ! Title & due date req.   |
| [x] User flows            |                             +---------------------------+
| [x] Wireframes            |
| Banner: "All subtasks     |   Tap "Delete Assignment"   +---------------------------+
| done. Mark complete?"     | --------------------------> | ConfirmDialog             |
| [ Mark Complete ]         |                             | "Delete assignment &      |
| [ Delete Assignment ]     | <-------------------------- |  all child subtasks?"     |
+---------------------------+        Tap "Cancel"         | [Cancel] [Delete]         |
```

---

### Wireframe Flow — US-03 (Focus Mode & Coin Rewards)
```text
+-------------------------+   Tap "Start focus"   +-------------------------+
| FocusSetupScreen        | --------------------> | FocusTimerScreen        |
| Target: Bio Ch.4        |   (dur>0, sound ok)   | [Active] [Rain]         |
| Duration: [*25m]        |                       |      ( 10:00 )          |
| Sound: [*Rain] [Ocn 🔒] |                       |   ( Companion )   ( || )|
| [ Start focus ]         |                       | [ Finish early ]        |
+-------------------------+                       | [ Cancel session ]      |
     |               ^                            +-------------------------+
     | Tap locked    | Tap "Cancel Session"          |                   |
     | sound         | (0 coins)                     | Timer = 00:00     | Tap "Cancel"
     v               |                               | or "Finish early" v
+------------------+ |                               v             +--------------------+
| Locked Prompt    | |                       +-------------------+ | ConfirmDialog      |
| "Unlock in Shop" | |                       | SessionComplete   | | "Full reward will  |
| [Go to Shop]     | |                       | Focused: 25m      | |  be lost. Cancel?" |
+------------------+ |                       | Coins: +25 (or 0  | | [Keep] [Cancel]    |
                     +---------------------- | if < 5 min)       | +--------------------+
                                             | [ Claim Coins ]   |
                                             +-------------------+
```

---

### Wireframe Flow — US-04 (Reward Shop, Wallet & Collection)
```text
+-------------------------+  Tap paid item   +---------------------------+
| ShopScreen     [* 120]  | ---------------> | PurchaseSheet (Valid)     |
| [Themes][Sounds][Comp.] |                  | Cozy Night  |  * 50       |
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

# 2 – APP WIDGETS

This section describes how the wireframes above are organized into Flutter widgets using **only `StatelessWidget`, `StatefulWidget`, `setState`, callbacks, and `Navigator`** (no external state-management frameworks). No Flutter code is included here—only the structural hierarchy and widget contracts.

---

## 2.1 Screen Decomposition

Each screen has **one top-level `...Screen` widget** divided into focused sections and sub-widgets.

### 1. `HomeScreen` (`StatefulWidget`)
```text
HomeScreen (StatefulWidget)
├── ScreenHeader (title: "TaskStella", trailing: CoinChip)
├── SingleChildScrollView
│   ├── HeroCard
│   │   ├── ThemeScene (background artwork)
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

### 2. `PlannerTasksScreen` (`StatefulWidget`)
```text
PlannerTasksScreen (StatefulWidget)
├── ScreenHeader (title: "Tasks", trailing: CoinChip)
├── SegmentedTabs (filters: All / Today / High / Done)
├── ListView
│   └── TaskCard (repeated for each filtered task, or EmptyState)
│       ├── Checkbox
│       ├── PriorityPill
│       └── DeleteIconButton (triggers ConfirmDialog)
├── FloatingAddButton (navigates to AddEditTaskScreen)
└── BottomNavBar (currentIndex: 1)
```

### 3. `AddEditTaskScreen` (`StatefulWidget`)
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

### 4. `AssignmentsScreen` (`StatefulWidget`)
```text
AssignmentsScreen (StatefulWidget)
├── ScreenHeader (title: "Assignments", trailing: CoinChip)
├── SegmentedTabs (filters: All / Upcoming / In Progress / Overdue / Completed)
├── ListView
│   └── AssignmentCard (repeated for each assignment, or EmptyState)
│       ├── StatusChip
│       ├── PriorityPill
│       └── ProgressBar (subtask completion ratio)
├── FloatingAddButton (navigates to AddEditAssignmentScreen)
└── BottomNavBar (currentIndex: 3)
```

### 5. `AddEditAssignmentScreen` (`StatefulWidget`)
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

### 6. `AssignmentDetailScreen` (`StatefulWidget`)
```text
AssignmentDetailScreen (StatefulWidget)
├── AppBar (title: "Assignment Detail", action: EditButton)
├── AssignmentSummarySection
│   ├── StatusChip & PriorityPill
│   └── ProgressBar (subtask progress)
├── AllSubtasksDoneBanner (shown only when all subtasks are done & not completed)
├── SubtaskListSection
│   ├── SectionHeader (title: "Subtasks", action: "+ Add Step")
│   └── SubtaskTile (repeated for each subtask, or EmptyState)
└── AssignmentFooterSection
    ├── PrimaryButton ("Mark Assignment Complete")
    └── DestructiveTextButton ("Delete Assignment" -> ConfirmDialog)
```

### 7. `FocusSetupScreen` (`StatefulWidget`)
```text
FocusSetupScreen (StatefulWidget)
├── ScreenHeader (title: "Focus Time", close button)
├── FocusTargetSection
│   └── PlanItemSelectorCard (displays selected Task/Assignment + PriorityPill)
├── DurationPickerSection
│   ├── DurationDisplay ("25 min")
│   └── ChipSelector (15m / 25m / 45m / 60m / Custom)
├── AmbientSoundSection
│   └── Wrap
│       └── SoundChip (repeated for each SoundItem; shows lock + price if unowned)
├── AntiFarmingNoticeBanner ("Stay on this screen to earn full coins.")
└── PrimaryButton ("Start focus" — disabled if duration <= 0)
```

### 8. `FocusTimerScreen` (`StatefulWidget` — owns `Timer.periodic`)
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

### 9. `SessionCompleteScreen` (`StatelessWidget`)
```text
SessionCompleteScreen (StatelessWidget)
├── ScreenHeader (title: "Session Complete")
├── CompanionView (celebration state)
├── SessionSummaryCard
│   ├── SummaryRow ("Time Focused")
│   ├── SummaryRow ("Session Type")
│   └── CoinChip (coins earned or anti-farming 0-coin message)
└── CompletionActionsFooter
    ├── PrimaryButton ("Claim Coins")
    └── SecondaryButton ("Start 5m Break")
```

### 10. `ShopScreen` (`StatefulWidget`)
```text
ShopScreen (StatefulWidget)
├── ScreenHeader (title: "Reward Shop", trailing: CoinChip)
├── SegmentedTabs (Themes / Sounds / Companions)
├── GridView
│   └── ShopItemCard (repeated for each item in selected ShopItemType)
│       ├── ItemPreviewBox
│       ├── ItemTitle
│       └── CoinChip (price) / OwnedBadge
├── SecondaryButton ("View My Collection")
└── BottomNavBar (currentIndex: 4)
```

### 11. `PurchaseSheet` (`StatelessWidget` — shown as modal bottom sheet)
```text
PurchaseSheet (StatelessWidget)
├── SheetDragHandle
├── ItemPreviewHeader (preview, item name, category, CoinChip price)
├── BalanceBreakdownSection (current balance, balance after purchase / missing coins error)
└── SheetActionButtons
    ├── PrimaryButton ("Confirm Purchase" — disabled if insufficient coins)
    └── SecondaryButton ("Cancel")
```

### 12. `MyCollectionScreen` (`StatefulWidget`)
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

All reusable widgets live in a dedicated shared folder (`lib/ui/widgets/`), separate from screen-specific widgets (`lib/ui/screens/`). Each widget below is reused across **2 or more screens**.

### Shared Folder Structure
```text
lib/
└── ui/
    ├── widgets/                  <-- Shared reusable widgets (used on 2+ screens)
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
    └── screens/                  <-- Top-level screens & screen-specific sub-widgets
        ├── home/
        ├── planner/
        ├── assignments/
        ├── focus/
        └── shop/
```

### Reusable Widgets Specification Table

| Widget | Type | Used In (2+ Screens) | Parameters |
|---|---|---|---|
| **`ScreenHeader`** | `StatelessWidget` | `HomeScreen`, `PlannerTasksScreen`, `AssignmentsScreen`, `FocusSetupScreen`, `SessionCompleteScreen`, `ShopScreen` | `title`, `trailing`, `onClose` |
| **`SectionHeader`** | `StatelessWidget` | `HomeScreen`, `AssignmentDetailScreen` | `title`, `actionLabel`, `onActionTap` |
| **`BottomNavBar`** | `StatelessWidget` | `HomeScreen`, `PlannerTasksScreen`, `AssignmentsScreen`, `ShopScreen` | `currentIndex`, `onTabSelected` |
| **`SegmentedTabs`** | `StatelessWidget` | `PlannerTasksScreen`, `AssignmentsScreen`, `ShopScreen`, `MyCollectionScreen` | `tabs`, `selectedIndex`, `onSelected` |
| **`PrimaryButton`** | `StatelessWidget` | `HomeScreen`, `AddEditTaskScreen`, `AddEditAssignmentScreen`, `AssignmentDetailScreen`, `FocusSetupScreen`, `SessionCompleteScreen`, `PurchaseSheet` | `label`, `onPressed`, `isEnabled` |
| **`SecondaryButton`** | `StatelessWidget` | `AddEditTaskScreen`, `FocusTimerScreen`, `SessionCompleteScreen`, `ShopScreen`, `PurchaseSheet` | `label`, `onPressed` |
| **`DestructiveTextButton`** | `StatelessWidget` | `AssignmentDetailScreen`, `FocusTimerScreen` | `label`, `icon`, `onPressed` |
| **`FloatingAddButton`** | `StatelessWidget` | `PlannerTasksScreen`, `AssignmentsScreen` | `tooltip`, `onPressed` |
| **`AppTextField`** | `StatelessWidget` | `AddEditTaskScreen`, `AddEditAssignmentScreen`, `AssignmentDetailScreen` (subtask input) | `label`, `controller`, `hintText`, `errorText`, `maxLines` |
| **`DatePickerRow`** | `StatelessWidget` | `AddEditTaskScreen`, `AddEditAssignmentScreen` | `label`, `selectedDate`, `onDateChanged`, `errorText` |
| **`ChipSelector`** | `StatelessWidget` | `AddEditTaskScreen`, `AddEditAssignmentScreen`, `FocusSetupScreen` | `options`, `selectedOption`, `onSelected` |
| **`TaskCard`** | `StatelessWidget` | `HomeScreen`, `PlannerTasksScreen` | `task`, `onToggle`, `onTap`, `onDelete` |
| **`AssignmentCard`** | `StatelessWidget` | `HomeScreen`, `AssignmentsScreen` | `assignment`, `status`, `onTap` |
| **`CoinChip`** | `StatelessWidget` | `HomeScreen`, `PlannerTasksScreen`, `AssignmentsScreen`, `SessionCompleteScreen`, `ShopScreen`, `PurchaseSheet` | `amount`, `showPlusSign` |
| **`PriorityPill`** | `StatelessWidget` | `HomeScreen`, `PlannerTasksScreen`, `AssignmentsScreen`, `AssignmentDetailScreen`, `FocusSetupScreen` | `priority` |
| **`StatusChip`** | `StatelessWidget` | `AssignmentsScreen`, `AssignmentDetailScreen`, `FocusTimerScreen` | `label`, `icon`, `variant` |
| **`ProgressBar`** | `StatelessWidget` | `HomeScreen`, `AssignmentsScreen`, `AssignmentDetailScreen` | `ratio`, `label` |
| **`EmptyState`** | `StatelessWidget` | `HomeScreen`, `PlannerTasksScreen`, `AssignmentsScreen`, `AssignmentDetailScreen` | `message`, `actionLabel`, `onAction` |
| **`ConfirmDialog`** | `StatelessWidget` | `PlannerTasksScreen`, `AssignmentDetailScreen`, `FocusTimerScreen` | `title`, `message`, `confirmLabel`, `onConfirm` |
| **`CompanionView`** | `StatelessWidget` | `HomeScreen`, `FocusTimerScreen`, `SessionCompleteScreen` | `avatarAssetPath`, `mood`, `size` |
| **`ThemeScene`** | `StatelessWidget` | `HomeScreen`, `FocusTimerScreen`, `ShopScreen` | `themeAssetPath`, `child` |
| **`SoundChip`** | `StatelessWidget` | `FocusSetupScreen`, `FocusTimerScreen` | `label`, `isSelected`, `isLocked`, `price`, `onTap` |
