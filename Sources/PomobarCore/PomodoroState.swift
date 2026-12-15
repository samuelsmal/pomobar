import Foundation

/// Pure Pomodoro state machine. Time only moves through `advance(by:)`.
public struct PomodoroState: Equatable, Sendable {
    public static let flashDuration: TimeInterval = 10
    public static let workBlocksPerLongBreak = 4

    public private(set) var phase: Phase = .work
    public private(set) var elapsed: TimeInterval = 0
    public private(set) var completedWork = 0
    public private(set) var isRunning = false
    /// A custom timer reached its end. The bar stays full until something new starts.
    public private(set) var isDone = false
    /// The phase that just ended; `nil` when not flashing.
    public private(set) var flashFrom: Phase?
    public private(set) var flashRemaining: TimeInterval = 0

    public init() {}

    public var isFlashing: Bool { flashFrom != nil }

    public var progress: Double { min(max(elapsed / phase.duration, 0), 1) }

    public var remainingMinutes: Int {
        Int((max(phase.duration - elapsed, 0) / 60).rounded(.up))
    }

    public mutating func advance(by dt: TimeInterval) {
        guard isRunning || (isDone && isFlashing), dt > 0 else { return }
        if isDone {
            countDownFlash(by: dt)
            return
        }
        if phase.isCustom, elapsed + dt >= phase.duration {
            elapsed = phase.duration
            isRunning = false
            isDone = true
            flashFrom = phase
            flashRemaining = Self.flashDuration
            return
        }
        var rest = dt
        var endedPhase: Phase?
        while elapsed + rest >= phase.duration {
            rest -= phase.duration - elapsed
            endedPhase = phase
            moveToNextPhase()
        }
        elapsed += rest
        if let endedPhase {
            // Only the most recent phase end flashes, for the full duration from now,
            // so a wake after a long sleep still shows that phases changed.
            flashFrom = endedPhase
            flashRemaining = Self.flashDuration
        } else {
            countDownFlash(by: rest)
        }
    }

    public mutating func toggleRunning() {
        if isDone {
            startPomodoro()
            return
        }
        isRunning.toggle()
        clearFlash()
    }

    public mutating func skip() {
        clearFlash()
        if phase.isCustom {
            elapsed = phase.duration
            isRunning = false
            isDone = true
        } else {
            moveToNextPhase()
        }
    }

    public mutating func startCustom(minutes: Int) {
        self = PomodoroState()
        phase = .custom(minutes: minutes)
        isRunning = true
    }

    public mutating func startPomodoro() {
        self = PomodoroState()
        isRunning = true
    }

    public mutating func reset() {
        self = PomodoroState()
    }

    private mutating func moveToNextPhase() {
        if phase == .work {
            completedWork += 1
            phase = completedWork % Self.workBlocksPerLongBreak == 0 ? .longBreak : .shortBreak
        } else {
            phase = .work
        }
        elapsed = 0
    }

    private mutating func countDownFlash(by dt: TimeInterval) {
        guard isFlashing else { return }
        flashRemaining -= dt
        if flashRemaining <= 0 { clearFlash() }
    }

    private mutating func clearFlash() {
        flashFrom = nil
        flashRemaining = 0
    }
}
