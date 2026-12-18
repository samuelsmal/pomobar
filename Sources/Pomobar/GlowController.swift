import AppKit
import PomobarCore
import SwiftUI

/// Shows the screen-edge glow on every display: click-through, never key,
/// on all Spaces and over full-screen apps, hidden from screen sharing.
@MainActor
final class GlowController {
    private var panels: [NSPanel] = []
    private var closeTask: Task<Void, Never>?

    func show(_ color: BarColor) {
        hide()
        let start = Date()
        // Read the screens each time, so displays added since launch are used.
        for screen in NSScreen.screens {
            let panel = NSPanel(
                contentRect: screen.frame,
                styleMask: [.borderless, .nonactivatingPanel],
                backing: .buffered,
                defer: false
            )
            panel.level = .screenSaver
            panel.isOpaque = false
            panel.backgroundColor = .clear
            panel.hasShadow = false
            panel.ignoresMouseEvents = true
            panel.sharingType = .none
            panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary, .ignoresCycle]
            panel.contentView = NSHostingView(rootView: GlowView(color: Color(nsColor: color.nsColor), start: start))
            panel.setFrame(screen.frame, display: false)
            panel.orderFrontRegardless()
            panels.append(panel)
        }
        closeTask = Task { [weak self] in
            try? await Task.sleep(for: .seconds(Glow.totalDuration + 0.1))
            guard !Task.isCancelled else { return }
            self?.hide()
        }
    }

    private func hide() {
        closeTask?.cancel()
        closeTask = nil
        for panel in panels { panel.orderOut(nil) }
        panels.removeAll()
    }
}

private struct GlowView: View {
    let color: Color
    let start: Date

    var body: some View {
        TimelineView(.animation) { context in
            Rectangle()
                .strokeBorder(color, lineWidth: 28)
                .blur(radius: 14)
                .opacity(Glow.opacity(at: context.date.timeIntervalSince(start)))
        }
        .ignoresSafeArea()
    }
}
