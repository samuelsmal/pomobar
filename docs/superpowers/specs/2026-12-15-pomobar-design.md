# Pomobar: design (short)

## Intent

A small Pomodoro timer in the macOS menu bar. No sound. The user sees the phase and the
progress at a glance from colour and a fill bar. Precise seconds do not add value.

## Goals

- Menu bar item shows a small progress bar (loading-bar style) that fills as the phase runs.
- Bar colour shows the phase: work red, short break green, long break blue, paused grey.
- At phase end, the bar flashes between the old and the new colour for about 10 s.
  Then the next phase starts automatically.
- Click menu: Start/Pause, Skip phase, Reset, Quit. The menu may show the phase name
  and the remaining minutes (coarse, e.g. "Work, ~12 min left").
- Defaults: 25 min work, 5 min short break, 15 min long break after every 4 work blocks.

## Non-goals

- Sound, system notifications, statistics, launch at login, settings screen
  (times are constants in code).

## Anti-goals

- A mm:ss countdown in the menu bar.
- A Dock icon or a main window.

## Approaches

1. **Native Swift, SwiftUI `MenuBarExtra`, Swift Package Manager (picked).** Small, no
   dependencies, menu bar native. The bar is drawn as an `NSImage` and used as the label.
2. Electron / web wrapper. Rejected: far too heavy for one menu bar item.
3. Xcode project with AppKit `NSStatusItem` only. Possible, but SwiftPM plus SwiftUI is
   less code and builds from the command line.

## Left to the builder

- Exact bar size (about 36 x 8 pt) and corner radius.
- Tick interval (1 s is fine; cheap).
- How the app is packaged as a `.app` bundle with `LSUIElement` set (script or Makefile).
- Timer state logic is pure and unit tested; drawing is checked by eye.
