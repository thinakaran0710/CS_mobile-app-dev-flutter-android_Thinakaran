# PocketPlan

A study planner that keeps tasks on the device. Flutter, Android.

**Status: written but not yet built or run.**

## The problem
Android can kill an app at any time. PocketPlan writes every change to storage at once, not on exit.

## Setup

    flutter create --platforms=android --project-name pocketplan .
    flutter pub get
    flutter test
    flutter run

`flutter --version` output: ______
Emulator API level: ______

## Navigation map

    Home (list + subject filter)
     |-- + button ------> Add task --Save or Back--> Home
     |-- row or pencil -> Edit task --Save or Back--> Home
     |-- bin icon ------> Delete dialog --Cancel, Delete or Back--> Home
    Back on Home leaves the app.

Back on Add or Edit discards what was typed.

## Decisions
- Storage: shared_preferences, one JSON list. Enough for a small list.
- Delete asks for confirmation.
- A task saved outside the active filter switches the filter to All, with a message.
- The filter is remembered after closing.
- First launch shows four seed tasks. Deleting all does not re-seed.
- Unreadable saved data is backed up, and the list starts empty.
- No permissions, login or network features.

## Style notes
- lib/styles.dart: spacing, colour theme, text styles.
- lib/task_row.dart: reusable task row.

## Evidence log

| # | Test | Expected | Actual | Screenshot |
|---|------|----------|--------|------------|
| 1 | Fresh install | 4 tasks, no crash | | |
| 2 | Tick Python exercises, add Past papers (Math, Day 5) | 5 tasks, 1 ticked | | |
| 3 | Force-stop, reopen | Same as test 2 | | |
| 4 | Delete, then Cancel | Task stays | | |
| 5 | Delete, confirm, reopen | Stays deleted | | |
| 6 | Filter Math, add Design task | Filter clears, task visible | | |
| 7 | Largest font | Nothing clipped | | |
| 8 | TalkBack on | Controls are named | | |

**Conclusion:** ______

**Not established:** behaviour on a physical device, or if killed during a write.

## AI assistance
The code, tests and this README were drafted with Claude (AI).
What I checked myself: ______
