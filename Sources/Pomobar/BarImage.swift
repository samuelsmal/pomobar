import AppKit
import PomobarCore

extension BarColor {
    fileprivate var nsColor: NSColor {
        switch self {
        case .red: .systemRed
        case .green: .systemGreen
        case .blue: .systemBlue
        case .purple: .systemPurple
        case .grey: .systemGray
        }
    }
}

/// Draws the menu bar progress bar: a rounded track filled left to right.
func barImage(_ appearance: BarAppearance) -> NSImage {
    let size = NSSize(width: 36, height: 10)
    let image = NSImage(size: size, flipped: false) { rect in
        let track = NSBezierPath(roundedRect: rect.insetBy(dx: 0.5, dy: 0.5), xRadius: 3, yRadius: 3)
        appearance.color.nsColor.withAlphaComponent(0.25).setFill()
        track.fill()
        appearance.color.nsColor.withAlphaComponent(0.8).setStroke()
        track.lineWidth = 1
        track.stroke()

        let fraction = min(max(appearance.fraction, 0), 1)
        if fraction > 0 {
            NSGraphicsContext.saveGraphicsState()
            track.addClip()
            appearance.color.nsColor.setFill()
            NSRect(x: 0, y: 0, width: rect.width * fraction, height: rect.height).fill()
            NSGraphicsContext.restoreGraphicsState()
        }
        return true
    }
    image.isTemplate = false
    return image
}
