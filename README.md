# PocketPlan

A study planner that keeps tasks on the device. Flutter, Android.

**Status:** APK built by GitHub Actions and tested on a physical Android phone on 30 December 2026.

## The problem
Android can kill an app at any time. PocketPlan writes every change to storage at once, not on exit.

## Setup

    flutter create --platforms=android --project-name pocketplan .
    flutter pub get
    flutter test
    flutter run

Or download the `pocketplan-apk` artifact from the Actions tab. The Flutter version used is printed in the build log.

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
- No login or network features.

## Style notes
- lib/styles.dart: spacing, colour theme, text styles.
- lib/task_row.dart: reusable task row.

## Evidence log

| # | Test | Expected | Result |
|---|------|----------|--------|
| 1 | Fresh install | 4 tasks, no crash | Pass |
| 2 | Tick Python exercises, add Past papers (Math, Day 5) | 5 tasks, 1 ticked | Pass |
| 3 | Force-stop, reopen | Same as test 2 | Pass |
| 4 | Delete, then Cancel | Task stays | Pass |
| 5 | Delete, confirm, reopen | Stays deleted | Pass |
| 6 | Filter Math, add Design task | Filter clears, task visible | Pass |
| 7 | Largest font | Nothing clipped | Pass |
| 8 | TalkBack on | Controls are named | Not tested |

**Conclusion:** Tasks stayed after a force-stop, and tests 1 to 7 passed on my phone. The automated tests passed in GitHub Actions.

**Not established:** TalkBack behaviour, other devices or emulators, or if the app is killed during a write.

## AI assistance
The code, tests and this README were drafted with Claude (AI).
What I checked myself: tests 1 to 7 on my Android phone.
