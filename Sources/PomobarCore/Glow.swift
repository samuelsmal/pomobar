import Foundation

/// The screen-edge glow shown when a phase or a custom timer ends.
public enum Glow {
    public static let pulses = 3
    public static let pulseDuration: TimeInterval = 1
    public static var totalDuration: TimeInterval { Double(pulses) * pulseDuration }

    /// The glow colour if a phase or custom timer ended between the two states, else `nil`.
    /// It is the colour of the phase now shown (purple for a custom timer that is done).
    /// Manual changes (skip, start, reset) clear the flash, so they never glow.
    public static func color(before: PomodoroState, after: PomodoroState) -> BarColor? {
        guard after.isFlashing else { return nil }
        let ended =
            !before.isFlashing || before.phase != after.phase || before.completedWork != after.completedWork
        return ended ? after.phase.color : nil
    }

    /// Opacity `t` seconds after the glow started: `pulses` smooth pulses, then 0.
    public static func opacity(at t: TimeInterval) -> Double {
        guard t >= 0, t < totalDuration else { return 0 }
        let s = sin(Double.pi * t / pulseDuration)
        return s * s
    }
}
