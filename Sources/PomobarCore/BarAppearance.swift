import Foundation

public enum BarColor: Equatable, Sendable {
    case red, green, blue, purple, grey
}

public struct BarAppearance: Equatable, Sendable {
    public let color: BarColor
    public let fraction: Double

    public init(color: BarColor, fraction: Double) {
        self.color = color
        self.fraction = fraction
    }
}

extension Phase {
    public var color: BarColor {
        switch self {
        case .work: .red
        case .shortBreak: .green
        case .longBreak: .blue
        case .custom: .purple
        }
    }
}

extension PomodoroState {
    /// `flashOn` is the blink toggle; it only matters while flashing.
    public func appearance(flashOn: Bool) -> BarAppearance {
        if isDone {
            let color: BarColor = isFlashing && !flashOn ? .grey : phase.color
            return BarAppearance(color: color, fraction: 1)
        }
        guard isRunning else { return BarAppearance(color: .grey, fraction: progress) }
        if let from = flashFrom, flashOn {
            return BarAppearance(color: from.color, fraction: 1)
        }
        return BarAppearance(color: phase.color, fraction: progress)
    }
}
