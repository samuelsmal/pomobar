# Pomobar

A small Pomodoro timer for the macOS menu bar. No sound, no window, no Dock icon.

The menu bar shows a progress bar that fills during each phase:

- red: work (25 min)
- green: short break (5 min)
- blue: long break (15 min, after every 4 work blocks)
- grey: paused

Custom timers of any length (1–600 min) show a purple bar. When one ends, the bar flashes
for 10 s and then stays full purple until you start something new. No break follows.
Start them from the menu ("Custom timer") or from Alfred (below).

When a phase ends, the bar flashes between the old and the new colour for about 10 s,
and a glow in the new colour pulses three times around the edge of every screen
(click-through, hidden from screen sharing).
The next phase starts automatically. Click the bar for Start/Pause, Skip phase, Reset and Quit.

## Build and run

Needs macOS 14 or later and Xcode command line tools.

```sh
make test   # unit tests
make app    # builds build/Pomobar.app
make run    # builds and opens it
```

To keep it, copy `build/Pomobar.app` to `/Applications`. Durations are constants in
`Sources/PomobarCore/Phase.swift`.

## Alfred (free version, no Powerpack)

Pomobar opens `pomobar://run?q=<text>` links. An Alfred Custom Search turns that into a keyword.

1. Open `build/Pomobar.app` once (or copy it to `/Applications`), so macOS knows `pomobar://`.
2. Add the Custom Search. Open this link once and confirm in Alfred:
   `alfred://customsearch/Pomobar/pomo/utf8/noplus/pomobar://run?q={query}`
   Or add it by hand: Alfred Preferences → Features → Web Search → Add Custom Search,
   URL `pomobar://run?q={query}`, keyword `pomo`.

Then, in Alfred:

- `pomo 10` (or `pomo 10m`): 10-minute custom timer
- `pomo p` (or `pomo pomodoro`): start the Pomodoro cycle
- `pomo stop`: reset

Other input does nothing. To test without Alfred: `open "pomobar://run?q=10"`.

## Development

```sh
make test                                              # unit tests
swift format lint --strict -r Package.swift Sources Tests   # format check
swift format -i -r Package.swift Sources Tests         # fix formatting
```

CI runs the format check, the tests and the app bundle build on every push and pull request.

## License

MIT
