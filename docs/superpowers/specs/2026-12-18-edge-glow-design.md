# Pomobar: screen-edge glow (short design)

## Intent

The menu bar flash is too easy to miss. At the end of a phase or a custom timer, show a
signal that is visible from the side of the eye, on the whole screen, without blocking work.

## Goals

- When a flash starts (a phase or a custom timer ends), a coloured border glows around the
  edge of every display. It pulses three times (fade in and out, about 1 s each, about 3 s in
  all) and then goes away. It does not follow the 10 s menu bar flash.
- Colour: the colour of the phase that comes next (red work, green short break,
  blue long break); purple when a custom timer is done.
- A band about 40 pt wide along each edge: full colour at the screen border, fading to clear towards the centre (gradient, no blur).
- Clicks and keys pass through. The glow never takes focus.
- Shows on all Spaces and over apps in full-screen mode.
- Hidden from screen sharing and recordings (`NSWindow.sharingType = .none`).
- The menu bar flash stays as it is.

## Non-goals

- A setting to turn it off, a colour wash, a break screen, a signal that stays until clicked.

## Approaches

1. **Edge glow (picked).** Visible from the side of the eye, does not cover work.
2. Colour wash over the whole screen. Rejected by the user: more disruptive.
3. Break screen that needs a click. Rejected by the user: stops work.

## Left to the builder

- Window setup: one borderless, transparent `NSPanel` per screen, level `.screenSaver`,
  `ignoresMouseEvents = true`, collection behaviour `[.canJoinAllSpaces, .fullScreenAuxiliary,
  .stationary, .ignoresCycle]`. Rebuild the windows each time the glow starts, so screen changes
  are picked up.
- Drawing: a SwiftUI view or a `CALayer` with an inner shadow / gradient border.
- Trigger: the change of `isFlashing` from false to true. A manual Skip, Start or Reset never glows.
- The decision "glow now, in which colour" is a pure function in `PomobarCore` with unit tests.
  The windows are checked by eye.
