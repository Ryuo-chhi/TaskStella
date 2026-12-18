# 07 Design Tokens

Design tokens are the named values behind the design: colors, text styles, spacing, radii and animation durations. Defining them once in `lib/ui/theme/` keeps every screen consistent and makes purchasable themes possible.

Values come from `TaskStella.figcraft` (`Theme / Light` variables) and `TaskStella-Design-Spec.md` sections 1.1 to 1.4. The Figma variables are exported in `tokens/taskstella.variables.json` if you want to compare names.

## Rule

Widgets never contain hex colors, font sizes or pixel values directly. They read them from the theme. If a value is missing, add it to the theme first.

## Colors: name by role, not by color

Name colors by what they do (`primary`, `textSecondary`), not what they look like (`sageGreen`). When the user equips a different theme, the role stays the same and only the value changes.

### Core and surface

| Role token      | Cream Meadow value | Use                                                              |
| --------------- | ------------------ | ---------------------------------------------------------------- |
| primary         | `#3F6B54`          | Primary buttons, active tab, active date, links, key icons       |
| primaryPressed  | `#2F5742`          | Pressed state of primary                                         |
| onPrimary       | `#FFFFFF`          | Text and icons on primary fill                                   |
| background      | `#FBF5EC`          | Screen background (Cream Meadow default theme)                   |
| surface         | `#FFFFFF`          | Inputs, sheets, bottom nav, stat cards                           |
| textPrimary     | `#25332C`          | Titles, body, big numbers, text on tint cards                    |
| textSecondary   | `#5B6760`          | Subtitles, hints, captions, inactive icons (13 sp+ on tints)     |
| disabledFill    | `#E5E3DC`          | Disabled control fill (contrast exempt)                          |
| disabledContent | `#8C9690`          | Disabled control text and icon (contrast exempt)                 |
| divider         | `#E8E1D5`          | Hairlines, empty progress track, optional 1 px input border      |

### Tints and illustration

| Role token   | Cream Meadow value | Use                                                        |
| ------------ | ------------------ | ---------------------------------------------------------- |
| tintSage     | `#DCE9D6`          | Hero card, success-leaning cards, low priority, completed  |
| tintLavender | `#E6E0F4`          | Focus cards, calm cards, upcoming                          |
| tintPeach    | `#F9DFD2`          | Task cards, warm cards, high priority, overdue             |
| tintButter   | `#FBEBC2`          | Notes, tips, highlight banners, coin chip, medium priority |
| illustration | `#A9C6A5`          | Hills, leaves, inactive fills                              |

### Accent, alert, warning, reward

| Role token   | Cream Meadow value | Use                                                        |
| ------------ | ------------------ | ---------------------------------------------------------- |
| accent       | `#6B5FA3`          | Focus accents, selected sound chip                         |
| onAccent     | `#FFFFFF`          | Text and icons on accent fill                              |
| accentOnTint | `#5E5296`          | Accent text on lavender tint (Upcoming status)             |
| alert        | `#A8452F`          | Overdue, high priority, errors, destructive text           |
| onAlert      | `#FFFFFF`          | Text on alert fill                                         |
| warning      | `#8A5A00`          | Medium priority text on butter or white                    |
| reward       | `#F2B84B`          | Coin fill, reward badges, streak flame. Fill only, no text |
| onReward     | `#25332C`          | Text and star icon on gold                                 |

### Overlays and depth

| Role token | Cream Meadow value            | Use                                                |
| ---------- | ----------------------------- | -------------------------------------------------- |
| scrim      | `#25332C` at 40% (`0x6625332C`) | Dialog and sheet backdrop                          |
| shadow     | `#25332C` at 4% (`0x0A25332C`)  | Nearly invisible shadow (`0 2 12`), use sparingly  |

### Theme scene (Cream Meadow)

| Role token     | Cream Meadow value | Use                         |
| -------------- | ------------------ | --------------------------- |
| sceneHillLight | `#CFE0C8`          | Theme scene back hill       |
| sceneHillMid   | `#A9C6A5`          | Theme scene middle hill     |
| sceneHillDeep  | `#7FA68A`          | Theme scene front hill      |
| sceneSun       | `#FBEBC2`          | Theme scene sun (Day scene) |
| sceneMoon      | `#FFFFFF`          | Theme scene moon            |
| sceneStar      | `#FFFFFF`          | Theme scene stars           |

### Priority and status pairings

Color is always paired with an icon or label. When a priority or status pill sits on a tinted card, the pill uses `surface` (`#FFFFFF`) fill so it stays readable.

| Semantic state           | Foreground token           | Background token           |
| ------------------------ | -------------------------- | -------------------------- |
| High priority / Overdue  | `alert` (`#A8452F`)        | `tintPeach` (`#F9DFD2`)    |
| Medium priority          | `warning` (`#8A5A00`)      | `tintButter` (`#FBEBC2`)   |
| Low priority / Completed | `primary` (`#3F6B54`)      | `tintSage` (`#DCE9D6`)     |
| Upcoming                 | `accentOnTint` (`#5E5296`) | `tintLavender` (`#E6E0F4`) |

Each purchasable theme provides the same set of role tokens with its own values, and must pass the contrast table in the spec (section 1.2) before it ships.

## Text styles (Nunito)

| Token        | Size (sp) | Weight                   | Color             |
| ------------ | --------- | ------------------------ | ----------------- |
| hero         | 28        | SemiBold                 | textPrimary       |
| bigNumber    | 56        | Bold                     | textPrimary       |
| sectionTitle | 18        | SemiBold                 | textPrimary       |
| body         | 15        | Regular, line height 1.5 | textPrimary       |
| caption      | 13        | Regular                  | textSecondary     |
| button       | 16        | SemiBold                 | depends on button |
| link         | 13        | SemiBold                 | primary           |

Nothing smaller than 12 sp. Map these onto Flutter's `TextTheme` so widgets can use `Theme.of(context).textTheme`.

## Spacing, radii, motion

| Token                     | Value                                  |
| ------------------------- | -------------------------------------- |
| space4, 8, 12, 16, 24, 32 | 8-point scale                          |
| screenPadding             | 20                                     |
| cardPadding               | 20                                     |
| sectionGap                | 28                                     |
| radiusInput               | 20                                     |
| radiusCard                | 28                                     |
| radiusHero, radiusSheet   | 32                                     |
| radiusPill                | fully rounded                          |
| durationMotion            | 300 ms, ease-in-out (range 250 to 350) |
| minTouchTarget            | 48 dp                                  |

## Theme switching at runtime

1. Each theme in the catalog maps to a full set of role tokens.
2. The root app widget holds the equipped theme id in its `State`.
3. When ShopService equips a new theme, the screen calls a callback that reaches the root, which calls `setState` and rebuilds `MaterialApp` with the new `ThemeData`.
4. Because widgets only read role tokens, every screen updates without changes.

Color values that do not fit `ThemeData` (tints, reward, illustration) can live in a small custom class registered as a theme extension, or in a class passed down with the theme. Pick one approach and document it here.
