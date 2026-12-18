# TaskStella — Milestone 3 Video Presentation Guide (Team 12)

> **Important Rule Reminder (40 Automatic Points!):**
> - **Max Time:** **8:00 max** for a pair (aim for **7:15 – 7:30** so you never go over!).
> - **Camera:** **Both faces visible** in a corner on top of the screen for the **entire video** (`-10` if hidden).
> - **Language:** Speak naturally in **Khmer** in your own words; keep **technical names in English** (`FocusService`, `WalletService`, `ShopService`, `StatefulWidget`, `copyWith`, etc.).
> - **No Script Reading:** Use the bullet points below as **memory cues only**—do NOT read them word-for-word (`-10` if reading a script).
> - **Deadline:** Friday, Dec 4, 11:59 PM (upload early!).

---

## 1. Time Budget (Target: 7 min 30 sec)

| Time | Duration | Speaker | Topic | Rubric Points Covered |
|---|---|---|---|---|
| **0:00 – 0:45** | 45s | Both (or Member A) | Problem, App Goal, 4 User Stories (`US-01`–`US-04`), Architecture | Problem (10) + User Stories (10) |
| **0:45 – 3:45** | 3m 00s | **Member A (Tiek Chhunhour)** | `US-01` & `US-02`: Flows, Wireframes, M2 Models/Services/Tests, Widgets | Model (10), Service (10), Tests (5), Flows/Wireframes (10), Widgets (5) |
| **3:45 – 7:00** | 3m 15s | **Member B (Yeat David)** | `US-03` & `US-04`: Flows, Wireframes, M2 Models/Services/Tests, Widgets | Model (10), Service (10), Tests (5), Flows/Wireframes (10), Widgets (5) |
| **7:00 – 7:30** | 30s | Both | Shared `lib/ui/widgets/` summary, `setState` + `Navigator` plan, Closing | Reusable Widgets (5) |

---

## 2. Talking-Point Cue Cards (Speak Naturally in Khmer — Keep English Terms)

### Part 1: Intro (0:00 – 0:45) — Both / Member A
**What to show on screen:** Cover slide / `Task_Stella.md` overview & Domain Model diagram.

- **សួស្តីលោកគ្រូ!** ពួកយើងជា **Team 12** (Tiek Chhunhour & Yeat David) សូមបង្ហាញពី **Milestone 3** របស់ App **TaskStella**។
- **Problem (10 pts):** សិស្ស/និស្សិតពិបាកគ្រប់គ្រង Task, Assignment និងងាយបាត់ Focus ពេលរៀន $\rightarrow$ **TaskStella** រួមបញ្ចូល Planner + Pomodoro Focus + Gamified Reward Shop (**100% offline**).
- **4 User Stories (10 pts):**
  - `US-01`: Daily Tasks
  - `US-02`: Assignments & Subtasks
  - `US-03`: Focus Timer & Star Coin Rewards
  - `US-04`: Wallet, Reward Shop & Collection
- **Architecture:** បំបែកជា 3 layers ច្បាស់លាស់ (`lib/model/`, `lib/service/`, `lib/ui/`) — Business logic ទាំងអស់នៅក្នុង Services មិនលាយក្នុង UI ទេ។

---

### Part 2: Member A — Tiek Chhunhour (0:45 – 3:45)
**What to show on screen:** `US-01` & `US-02` User Flows $\rightarrow$ Wireframes $\rightarrow$ Domain Model (`PlanItem`, `Task`, `Assignment`, `Subtask`) $\rightarrow$ `TaskService` / `AssignmentService` & tests $\rightarrow$ Widget Tree.

#### A. `US-01` (Daily Task Management) — ~1m 15s
- **Show Flow & Wireframes:** `HomeScreen` $\rightarrow$ `PlannerTasksScreen` $\rightarrow$ `AddEditTaskScreen` (បង្ហាញ error path ពេល Title ទទេ + `ConfirmDialog` ពេល Delete).
- **M2 Model & Service Link:**
  - `Task` extends `PlanItem` (Inheritance — share `id`, `title`, `priority`, `status`, `createdAt`).
  - Tap Save $\rightarrow$ ហៅ `TaskService.createTask()` (trim title, reject empty title, default `TaskStatus.todo`).
  - Tap Checkbox $\rightarrow$ ហៅ `completeTask()` / `uncompleteTask()` $\rightarrow$ ប្តូរ `status` (**0 coins** ដើម្បីការពារ checkbox farming!).
  - Tap Delete + Confirm $\rightarrow$ ហៅ `deleteTask()`.

#### B. `US-02` (Assignments & Subtasks) — ~1m 15s
- **Show Flow & Wireframes:** `AssignmentsScreen` $\rightarrow$ `AddEditAssignmentScreen` $\rightarrow$ `AssignmentDetailScreen` (បង្ហាញ `AllSubtasksDoneBanner` + Cascade Delete `ConfirmDialog`).
- **M2 Model & Service Link:**
  - `Assignment` extends `PlanItem` និង **Composition (`*--`)** ជាមួយ `Subtask`.
  - Tap `+ Add Subtask` $\rightarrow$ `AssignmentService.addSubtask()`; Toggle $\rightarrow$ `toggleSubtask()` (គណនា `progressRatio` ថ្មី **មិន** auto-complete Assignment ទេ!).
  - Tap Delete Assignment $\rightarrow$ `deleteAssignment()` លុបទាំង Assignment និង Subtasks ទាំងអស់ (**cascade delete**).
- **Tests (Business Cases):** Blank title rejected, editing preserves subtasks, completing all subtasks leaves assignment open, cascade delete removes child subtasks.

#### C. Member A Widgets — ~30s
- **Show Decomposition:** `PlannerTasksScreen`, `AssignmentsScreen`, `AssignmentDetailScreen` ជា `StatefulWidget`.
- **Reusable Widgets (`lib/ui/widgets/`):** `TaskCard`, `AssignmentCard`, `PriorityPill` (icon + text, មិនប្រើតែពណ៌), `ProgressBar`, `ConfirmDialog`, `BottomNavBar`.

---

### Part 3: Member B — Yeat David (3:45 – 7:00)
**What to show on screen:** `US-03` & `US-04` User Flows $\rightarrow$ Wireframes (Figma / report) $\rightarrow$ Domain Model (`FocusSession`, `Wallet`, `CoinTransaction`, `ShopItem`, `Inventory`) $\rightarrow$ Services & Unit Tests $\rightarrow$ Widget Tree.

#### A. `US-03` (Focus Mode & Star Coin Rewards) — ~1m 20s
- **Show Flow & Wireframes:** `FocusSetupScreen` $\rightarrow$ `FocusTimerScreen` (`Running` / `Paused` / `Finish early` / `Cancel Dialog`) $\rightarrow$ `SessionCompleteScreen`.
- **Explain M2 Model:**
  - `FocusSession` ប្រើ `SessionType` (`focus`, `shortBreak`, `longBreak`), `SessionStatus` (`running`, `paused`, `completed`, `cancelled`), auto-generated UUID + immutable `copyWith` (រក្សា `id` ដើមតាម private constructor `FocusSession._`).
- **Which Service Methods Are Called & What Changes:**
  - Tap **Start Focus** $\rightarrow$ ហៅ `FocusService.startSession()`:
    - Check `plannedMinutes > 0`, មិនអាចបើក session ២ ព្រមគ្នា (`!s.isEnded`), និង check ជាមួយ `ShopService.isOwned(soundId)` (ការពារប្រើ sound ដែលមិនទាន់ទិញ!).
    - បង្កើត `FocusSession` ថ្មី (`status: running`).
  - Tap **Pause / Resume** $\rightarrow$ ហៅ `pause()` / `resume()` (ប្តូរ `status` ដោយ `copyWith` + `_replace` ក្នុង `_sessions`).
  - Tap **Cancel session** $\rightarrow$ `ConfirmDialog` $\rightarrow$ ហៅ `cancelSession()` (`status: cancelled`, **0 coins**).
  - Timer ដល់ `00:00` ឬ **Finish early** $\rightarrow$ `completeSession()` $\rightarrow$ នៅ `SessionCompleteScreen` tap **Claim Coins** $\rightarrow$ ហៅ `claimReward()`:
    - **Business Algorithm (Anti-farming):** `< 300s` (5 min) = **0 coins**; Full session = `actualSeconds ~/ 60` (`1` coin/min); Finish early ($\ge 300s$) = `actualSeconds ~/ 120` (`0.5` coin/min, round down ដោយ `~/`).
    - **Multi-entity call:** ហៅ `WalletService.award()` បន្ថែម `Wallet.balance` + បន្ថែម `CoinTransaction` ថ្មី និង lock `isRewardClaimed = true` (មិនអាច claim ២ ដង ហើយ Break session មិនបានកាក់ទេ!).

#### B. `US-04` (Wallet, Reward Shop & Collection) — ~1m 05s
- **Show Flow & Wireframes:** `ShopScreen` (`Themes` / `Sounds` / `Companions`) $\rightarrow$ `PurchaseSheet` (បង្ហាញ **Valid State** vs **Insufficient Coins Error State**) $\rightarrow$ `MyCollectionScreen`.
- **Explain M2 Model:**
  - `Wallet` **Composition (`*--`)** ជាមួយ `CoinTransaction` (`balance >= 0`, `List.unmodifiable(history)`).
  - `ShopItem` ជា **abstract class** មាន 3 subclasses: `ThemeItem`, `SoundItem`, `CompanionItem` (override `type`).
  - `Inventory` ផ្ទុក `Set.unmodifiable(ownedItemIds)` និង `equippedThemeId` / `equippedSoundId` / `equippedAvatarId` (បំបែក Static Catalog ពី User State).
- **Which Service Methods Are Called & What Changes:**
  - Switch Tab $\rightarrow$ `ShopService.itemsByType(type)`.
  - Check Owned $\rightarrow$ `ShopService.isOwned(itemId)` (Starter item `isStarter == true` ឬនៅក្នុង `Inventory`, unknown ID return `false` មិន crash UI).
  - Tap **Confirm Purchase** $\rightarrow$ ហៅ `ShopService.purchase()` (**Multi-entity & Atomic**):
    - Check unknown ID $\rightarrow$ check មិនទាន់ own (រារាំងទិញម្តងទៀត/ទិញ starter item) $\rightarrow$ ហៅ `WalletService.spend()` **មុន** update `Inventory`.
    - បើលុយមិនគ្រប់ `spend()` throw `StateError` ភ្លាម $\rightarrow$ `balance` និង `Inventory` **មិនផ្លាស់ប្តូរអ្វីទាំងអស់!** បើគ្រប់ ទើបកាត់កាក់ (`-amount`) និងបន្ថែម `itemId` ចូល `Inventory.ownedItemIds`.
  - Tap **Equip** $\rightarrow$ ហៅ `ShopService.equip()` (reject unowned item, ប្រើ `switch (item.type)` update slot ត្រឹមត្រូវ).

#### C. Member B Unit Tests (Business Cases, Not CRUD) — ~25s
- **Show test files (`wallet_service_test.dart`, `shop_service_test.dart`, `focus_service_test.dart`):**
  - **Wallet:** Duplicate `(type, sourceId)` rejected, spending exact balance leaves `0`, overspending rejected with unchanged state, `history()` newest-first & unmodifiable.
  - **Shop:** Atomic purchase (`100 -> 50` + owned + transaction), insufficient coins (`40 < 100` $\rightarrow$ unchanged), duplicate & starter buy blocked, unowned equip blocked.
  - **Focus:** Full 25m (`1500s`) = `25` coins + duplicate claim blocked, early 9m (`540s`) = `4` coins, `< 5m` (`299s`) = `0` coins, break & cancelled sessions rejected, unowned sound & concurrent session rejected.

#### D. Member B Widgets — ~25s
- **Show Decomposition:**
  - `FocusTimerScreen` (`StatefulWidget` — កាន់ `Timer.periodic`), `FocusSetupScreen`, `ShopScreen`, `MyCollectionScreen` (`StatefulWidget`).
  - `SessionCompleteScreen` & `PurchaseSheet` (`StatelessWidget` — បង្ហាញទិន្នន័យ + ហៅ callback ឡើងលើ).
- **Reusable Widgets (`lib/ui/widgets/`):** `CoinChip` (6 screens), `SoundChip`, `CompanionView`, `ThemeScene`, `SegmentedTabs`, `PrimaryButton`, `SecondaryButton`.

---

### Part 4: Closing (7:00 – 7:30) — Both
- **Shared Widgets Folder:** Reusable widgets ទាំងអស់ដាក់ក្នុង `lib/ui/widgets/` ដាច់ដោយឡែកពី `lib/ui/screens/` ហើយប្រើតែ built-in Flutter (`StatefulWidget`, `setState`, callbacks, `Navigator`) សម្រាប់ Milestone 4។
- **អរគុណលោកគ្រូ!**

---

## 3. Pre-Recording Checklist (Protect Your 40 Automatic Points!)

- [ ] **Dry run with timer:** Total length between **6:45 and 7:45** (strictly under **8:00**).
- [ ] **Both faces visible** in the corner on top of the screen for the **entire** video (Zoom/OBS/Loom/Canva).
- [ ] **Speak naturally in Khmer** (keep technical class/method/widget names in English) — **do NOT read** from a script!
- [ ] **Audio test:** Clear voice for both Member A and Member B, no background echo.
- [ ] **Screen content ready to click through smoothly:**
  - `docs/Task_Stella.md` / `docs/MILLESTONE-3-Report.md` (Flows, Wireframes, Widget Trees, Reusable Widgets table)
  - Figma / Draw.io diagrams (if showing original tool)
  - VS Code open to `lib/service/` and `test/service/` (quick glimpse when explaining M2 service calls & business test cases)
- [ ] **Upload before Friday, Dec 4, 11:59 PM** (leave 30–60 min buffer for rendering & Moodle upload!).
