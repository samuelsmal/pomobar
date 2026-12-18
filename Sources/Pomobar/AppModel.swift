import AppKit
import Observation
import PomobarCore

@MainActor @Observable
final class AppModel {
    private(set) var state = PomodoroState()
    private(set) var flashOn = false

    @ObservationIgnored private var timer: Timer?
    @ObservationIgnored private var lastTick = Date()
    @ObservationIgnored private let glow = GlowController()

    init() {
        let timer = Timer(timeInterval: 0.5, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.tick() }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    func toggle() {
        state.toggleRunning()
        flashOn = false
    }
    func skip() {
        state.skip()
        flashOn = false
    }
    func reset() {
        state.reset()
        flashOn = false
    }
    func apply(_ command: Command) {
        state.apply(command)
        restartClock()
    }
    func startCustom(minutes: Int) { apply(.custom(minutes: minutes)) }

    /// Shows a small box to type minutes; invalid input is ignored.
    func askCustomMinutes() {
        NSApp.activate()
        let alert = NSAlert()
        alert.messageText = "Custom timer"
        alert.informativeText = "Minutes (1–\(Command.maxMinutes)):"
        let field = NSTextField(frame: NSRect(x: 0, y: 0, width: 200, height: 24))
        alert.accessoryView = field
        alert.addButton(withTitle: "Start")
        alert.addButton(withTitle: "Cancel")
        alert.window.initialFirstResponder = field
        // A Dock-less app may not become key on its own: float the box and focus the field.
        alert.window.level = .floating
        alert.layout()
        alert.window.makeFirstResponder(field)
        guard alert.runModal() == .alertFirstButtonReturn,
            case .custom(let minutes)? = Command.parse(field.stringValue)
        else { return }
        startCustom(minutes: minutes)
    }

    var statusLine: String {
        if state.isDone { return "\(state.phase.title) done" }
        let text = "\(state.phase.title), ~\(state.remainingMinutes) min left"
        return state.isRunning ? text : "Paused: \(text)"
    }

    private func restartClock() {
        flashOn = false
        lastTick = Date()
    }

    private func tick() {
        let now = Date()
        // Wall-clock delta, so time asleep is counted on wake.
        let before = state
        state.advance(by: now.timeIntervalSince(lastTick))
        if let color = Glow.color(before: before, after: state) { glow.request(color) }
        lastTick = now
        flashOn = state.isFlashing ? !flashOn : false
    }
}
