import Foundation

public enum Phase: Equatable, Sendable {
    case work, shortBreak, longBreak
    /// A one-off timer of any length; no phase follows it.
    case custom(minutes: Int)

    public var duration: TimeInterval {
        switch self {
        case .work: 25 * 60
        case .shortBreak: 5 * 60
        case .longBreak: 15 * 60
        case .custom(let minutes): TimeInterval(minutes * 60)
        }
    }

    public var title: String {
        switch self {
        case .work: "Work"
        case .shortBreak: "Short break"
        case .longBreak: "Long break"
        case .custom: "Timer"
        }
    }

    public var isCustom: Bool {
        if case .custom = self { true } else { false }
    }
}
