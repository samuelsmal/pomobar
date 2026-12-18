/// Holds back a glow while nobody can see it (screens asleep or session locked)
/// and plays the latest one when the screen is visible again.
public struct GlowGate: Equatable, Sendable {
    private var screensAsleep = false
    private var locked = false
    private var pending: BarColor?

    public init() {}

    private var isVisible: Bool { !screensAsleep && !locked }

    /// The colour to show now, or `nil` if it is held back.
    public mutating func request(_ color: BarColor) -> BarColor? {
        if isVisible { return color }
        pending = color
        return nil
    }

    /// The held-back colour to show now, if the screen just became visible.
    public mutating func setScreensAsleep(_ asleep: Bool) -> BarColor? {
        screensAsleep = asleep
        return releaseIfVisible()
    }

    /// The held-back colour to show now, if the screen just became visible.
    public mutating func setLocked(_ isLocked: Bool) -> BarColor? {
        locked = isLocked
        return releaseIfVisible()
    }

    private mutating func releaseIfVisible() -> BarColor? {
        guard isVisible, let color = pending else { return nil }
        pending = nil
        return color
    }
}
