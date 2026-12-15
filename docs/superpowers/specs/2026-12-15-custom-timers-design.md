# Pomobar: custom timers and Alfred (short design)

## Intent

Start a timer of any length (for example 10 min for e-mail, then 30 min for a blog post)
from the Alfred palette, without the Alfred Powerpack and without a new keyboard shortcut.
No reason or label is captured.

## Goals

- `pomobar://` URL scheme. The app handles `pomobar://run?q=<text>`:
  - a whole number of minutes, 1 to 600 (for example `10`, `10m`) → custom timer
  - `p` or `pomodoro` → start the Pomodoro cycle at work, 0 progress
  - `stop` → reset (paused, Pomodoro work, 0 progress)
  - anything else → ignored
- Alfred Custom Search, keyword `pomo`, URL `pomobar://run?q={query}`, added with one
  `alfred://customsearch/...` link given in the README. Use: `pomo 10`, `pomo p`, `pomo stop`.
- Custom timer: purple bar that fills over its length. Pause and Start work as for phases (grey when paused).
- When a custom timer ends: the bar flashes purple / grey for 10 s, then stays full purple and
  still ("done"). No break follows. Start in the menu then starts the Pomodoro cycle.
- Starting a custom timer replaces whatever runs now. Starting the Pomodoro cycle replaces a custom timer.
- Menu: a "Custom timer" submenu with 5, 10, 15, 30, 45, 60 min and "Other…", which opens a
  small dialog with a text field for minutes.
- Menu status line for a custom timer: "Timer, ~N min left", or "Timer done".

## Non-goals

- Labels, history, Alfred Powerpack workflows, Spotlight / App Intents, live Alfred suggestions.

## Approaches

1. **Alfred Custom Search plus a `pomobar://` URL (picked).** Free Alfred feature, uses the palette
   the user already knows. Cost: no feedback in Alfred; wrong input does nothing.
2. Spotlight App Intents. Rejected: needs a full Xcode project; a second palette for the user.
3. Menu text field only. Kept as an addition (the "Custom timer" submenu), not as the only way.

## Left to the builder

- The exact state model (for example a mode enum next to the Pomodoro phase).
- How the URL reaches the app (an `NSApplicationDelegate` `application(_:open:)` is the likely path,
  because a `MenuBarExtra`-only app has no view for `onOpenURL`).
- The URL needs `CFBundleURLTypes` in `Info.plist`. The app must be opened once (or be in
  `/Applications`) so macOS knows the scheme.
- Parsing and state are pure and unit tested; Alfred and the dialog are checked by hand.
