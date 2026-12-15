import Foundation

/// What a `pomobar://run?q=<text>` link (or the menu's "Other…" box) asks for.
public enum Command: Equatable, Sendable {
    case custom(minutes: Int)
    case pomodoro
    case stop

    public static let maxMinutes = 600

    /// Accepts whole minutes 1…600 with an optional "m", "p"/"pomodoro" or "stop".
    /// Case and outer spaces are ignored. Anything else gives `nil`.
    public static func parse(_ text: String) -> Command? {
        var word = text.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        switch word {
        case "p", "pomodoro": return .pomodoro
        case "stop": return .stop
        default: break
        }
        if word.hasSuffix("m") { word.removeLast() }
        guard let minutes = Int(word), (1...maxMinutes).contains(minutes) else { return nil }
        return .custom(minutes: minutes)
    }

    public init?(url: URL) {
        guard url.scheme == "pomobar", url.host == "run",
            let query = URLComponents(url: url, resolvingAgainstBaseURL: false)?
                .queryItems?.first(where: { $0.name == "q" })?.value,
            let command = Command.parse(query)
        else { return nil }
        self = command
    }
}

extension PomodoroState {
    public mutating func apply(_ command: Command) {
        switch command {
        case .custom(let minutes): startCustom(minutes: minutes)
        case .pomodoro: startPomodoro()
        case .stop: reset()
        }
    }
}
