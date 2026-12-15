# Custom Timers and Alfred Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Start custom-length timers in Pomobar from Alfred (free Custom Search) and from the menu.

**Architecture:** Add a `.custom(minutes:)` phase and a "done" state to the pure `PomodoroState`, plus a pure `Command` parser for `pomobar://run?q=` URLs. The app registers the URL scheme, receives URLs through an `NSApplicationDelegate`, and adds a "Custom timer" submenu.

**Tech Stack:** Swift 6, SwiftPM, SwiftUI `MenuBarExtra`, AppKit, XCTest.

**Spec:** `docs/superpowers/specs/2026-12-15-custom-timers-design.md` (base app: `docs/superpowers/specs/2026-12-15-pomobar-design.md`)

## Global Constraints

- URL: `pomobar://run?q=<text>`. `q` = whole minutes 1…600 (optional `m` suffix) → custom; `p`/`pomodoro` → Pomodoro; `stop` → reset; else ignored.
- Alfred keyword `pomo`, URL `pomobar://run?q={query}`. No Powerpack.
- Custom timer colour purple; paused grey. End: flash purple/grey 10 s, then full purple and still. No break follows.
- A new start replaces what runs now. Start after "done" starts the Pomodoro cycle.
- Menu presets: 5, 10, 15, 30, 45, 60 min, and "Other…" (dialog with text field).
- Status line: "Timer, ~N min left" or "Timer done".
- No labels, no history. The folder has no git: skip commit steps.

## Review Focus

- Edge input: `0`, `601`, `-5`, `10.5`, ` 10 `, `10M`, `PomoDoro`, empty → only valid ones accepted, case and outer spaces ignored.
- Bad URLs: wrong scheme, wrong host, no `q` → ignored.
- Sleep past the end of a custom timer → state is "done" (no next phase), flash once.
- Pause / Start while a custom timer is "done" → Start begins the Pomodoro cycle.
- App not running when Alfred opens the URL → app launches and starts the timer (manual check).

---

### Task 1: Custom phase and done state

**Files:**
- Modify: `Sources/PomobarCore/Phase.swift`, `Sources/PomobarCore/PomodoroState.swift`, `Sources/PomobarCore/BarAppearance.swift`
- Test: `Tests/PomobarCoreTests/CustomTimerTests.swift`

**Interfaces:**
- Produces:
  - `Phase.custom(minutes: Int)`; `duration = minutes * 60`; `title = "Timer"`; `color = .purple`
  - `BarColor.purple`
  - `PomodoroState.isDone: Bool` (custom timer ended)
  - `mutating func startCustom(minutes: Int)` — fresh state, phase `.custom`, running
  - `mutating func startPomodoro()` — fresh state, phase `.work`, running
  - `toggleRunning()` when `isDone` → `startPomodoro()`
  - `skip()` on a custom phase → done state, no flash

- [ ] **Step 1: Write failing tests**

```swift
func testStartCustomRunsPurple()       // startCustom(minutes: 10) → phase == .custom(minutes: 10), isRunning, appearance(flashOn:false).color == .purple
func testCustomProgress()              // startCustom(10); advance(300) → progress == 0.5, remainingMinutes == 5
func testCustomEndIsDoneAndFlashes()   // startCustom(10); advance(600) → isDone, !isRunning, flashFrom == .custom(minutes: 10), progress == 1
func testDoneFlashAlternatesPurpleGrey() // after end: flashOn true → .purple, false → .grey, fraction 1 both
func testDoneAfterFlashIsFullPurple()  // after end, advance(10) → !isFlashing, color == .purple, fraction == 1
func testSleepPastCustomEndStaysDone() // startCustom(10); advance(5000) → isDone, phase == .custom(minutes: 10), completedWork == 0, isFlashing
func testStartWhenDoneStartsPomodoro() // after end, toggleRunning → phase == .work, isRunning, !isDone, elapsed == 0
func testStartCustomReplacesPomodoro() // startPomodoro; advance(100); startCustom(5) → phase == .custom(minutes: 5), elapsed == 0
func testStartPomodoroReplacesCustom() // startCustom(5); startPomodoro → phase == .work, isRunning, elapsed == 0
func testSkipCustomGoesDoneNoFlash()   // startCustom(5); skip → isDone, !isFlashing
func testPausedCustomIsGrey()          // startCustom(5); toggleRunning → color == .grey, !isDone
```

- [ ] **Step 2: Run** `swift test` — Expected: compile failure (`custom`, `startCustom` not defined).

- [ ] **Step 3: Implement.** In `advance(by:)`: when a `.custom` phase reaches its duration, set `elapsed = duration`, `isRunning = false`, `isDone = true`, flash from that phase for the full `flashDuration`, and stop the loop. The flash countdown must also run when `isDone` (not running): change the early guard to `guard (isRunning || isDone && isFlashing), dt > 0`. In `appearance(flashOn:)`: if `isDone` → flashing && !flashOn ? grey : purple, fraction 1; check this before the paused-grey rule. `moveToNextPhase()` is not used for custom phases.

- [ ] **Step 4: Run** `swift test` — Expected: all tests PASS (17 old + 11 new).

### Task 2: Command parser

**Files:**
- Create: `Sources/PomobarCore/Command.swift`
- Test: `Tests/PomobarCoreTests/CommandTests.swift`

**Interfaces:**
- Consumes: Task 1 `startCustom`, `startPomodoro`, `reset`.
- Produces:
  - `public enum Command: Equatable, Sendable { case custom(minutes: Int), pomodoro, stop }`
  - `public static func parse(_ text: String) -> Command?`
  - `public init?(url: URL)` — scheme `pomobar`, host `run`, query item `q`
  - `public extension PomodoroState { mutating func apply(_ command: Command) }`
  - `public static let maxMinutes = 600` on `Command`

- [ ] **Step 1: Write failing tests**

```swift
func testParsesMinutes()          // "10" → .custom(minutes: 10); "10m" → same; " 10M " → same
func testRejectsOutOfRange()      // "0", "601", "-5" → nil; "600" → .custom(minutes: 600); "1" → .custom(minutes: 1)
func testRejectsNonWhole()        // "10.5", "abc", "" → nil
func testParsesWords()            // "p", "pomodoro", "PomoDoro" → .pomodoro; "stop", "STOP" → .stop
func testURL()                    // URL("pomobar://run?q=10") → .custom(10); "pomobar://run?q=pomodoro" → .pomodoro
func testURLPercentEncoded()      // "pomobar://run?q=%2010%20" → .custom(10)
func testBadURLs()                // "http://run?q=10", "pomobar://other?q=10", "pomobar://run" → nil
func testApply()                  // apply(.custom(5)) → phase .custom(5) running; apply(.pomodoro) → .work running; apply(.stop) → == PomodoroState()
```

- [ ] **Step 2: Run** `swift test` — Expected: compile failure.
- [ ] **Step 3: Implement** (trim whitespace, lowercase, drop one trailing `m`, `Int(_:)`, range check).
- [ ] **Step 4: Run** `swift test` — Expected: all PASS.

### Task 3: App wiring, menu, Alfred link

**Files:**
- Modify: `Sources/Pomobar/AppModel.swift`, `Sources/Pomobar/PomobarApp.swift`, `Sources/Pomobar/BarImage.swift` (purple → `NSColor.systemPurple`), `Resources/Info.plist`, `README.md`
- Create: `Sources/Pomobar/AppDelegate.swift`

**Interfaces:**
- Consumes: `Command`, `PomodoroState.apply`, `isDone`, `startCustom`.
- Produces: `AppModel.apply(_ command: Command)`, `AppModel.startCustom(minutes: Int)`, `AppModel.askCustomMinutes()`.

- [ ] **Step 1: URL scheme.** Add `CFBundleURLTypes` with `CFBundleURLName` `local.pomobar`, `CFBundleURLSchemes` `[pomobar]` to `Info.plist`.
- [ ] **Step 2: Delegate.** `final class AppDelegate: NSObject, NSApplicationDelegate` with `application(_:open urls: [URL])` → `Command(url:)` → `model.apply`. Wire with `@NSApplicationDelegateAdaptor`; the delegate owns the `AppModel`, the App reads it from the delegate. Reason: `MenuBarExtra` has no view for `onOpenURL`, and the URL can arrive before the menu opens.
- [ ] **Step 3: Menu.** "Custom timer" `Menu` with buttons 5, 10, 15, 30, 45, 60 min, a divider, "Other…" → `askCustomMinutes()`: `NSApp.activate()`, `NSAlert` with an `NSTextField` accessory, Start / Cancel buttons; parse with `Command.parse`; ignore invalid input. Status line: custom running/paused → "Timer, ~N min left" (with "Paused: " prefix when paused); done → "Timer done". Start/Pause button title: "Start" when done.
- [ ] **Step 4: README.** Add an "Alfred" section: click `alfred://customsearch/Pomobar/pomo/utf8/noplus/pomobar://run?q={query}` once (or add the Custom Search by hand: Alfred Preferences → Features → Web Search → Add Custom Search, URL `pomobar://run?q={query}`, keyword `pomo`). List `pomo 10`, `pomo p`, `pomo stop`. Note: open `Pomobar.app` once so macOS knows the `pomobar://` scheme.
- [ ] **Step 5: Verify build.** Run: `make test && make app` — Expected: all tests PASS, app built.
- [ ] **Step 6: Verify the URL by hand.** Quit the running app. Run: `open "pomobar://run?q=1"` — Expected: the app launches and a purple bar appears. After 1 min, it flashes, then stays full purple. Run `open "pomobar://run?q=stop"` — Expected: grey empty bar.
