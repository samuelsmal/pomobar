import AppKit
import PomobarCore
import SwiftUI

/// Shows the screen-edge glow on every display: click-through, never key,
/// on all Spaces and over full-screen apps, hidden from screen sharing.
@MainActor
final class GlowController {
    private var panels: [NSPanel] = []
    private var closeTask: Task<Void, Never>?
    private var gate = GlowGate()
    private var observers: [(NotificationCenter, NSObjectProtocol)] = []

    init() {
        // Hold the glow back while the screens sleep or the session is locked,
        // so a phase end during sleep still glows when the user is back.
        let workspace = NSWorkspace.shared.notificationCenter
        observe(workspace, NSWorkspace.screensDidSleepNotification) { $0.gate.setScreensAsleep(true) }
        observe(workspace, NSWorkspace.screensDidWakeNotification) { $0.gate.setScreensAsleep(false) }
        let distributed = DistributedNotificationCenter.default()
        observe(distributed, Notification.Name("com.apple.screenIsLocked")) { $0.gate.setLocked(true) }
        observe(distributed, Notification.Name("com.apple.screenIsUnlocked")) { $0.gate.setLocked(false) }
    }

    /// Shows the glow now, or as soon as the screen is visible again.
    func request(_ color: BarColor) {
        if let color = gate.request(color) { show(color) }
    }

    private func observe(
        _ center: NotificationCenter,
        _ name: Notification.Name,
        _ update: @escaping @MainActor (GlowController) -> BarColor?
    ) {
        let token = center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
            MainActor.assumeIsolated {
                guard let self, let color = update(self) else { return }
                self.show(color)
            }
        }
        observers.append((center, token))
    }

    private func show(_ color: BarColor) {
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
            panel.hidesOnDeactivate = false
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
            ZStack {
                edge(.top, from: .top, to: .bottom)
                edge(.bottom, from: .bottom, to: .top)
                edge(.leading, from: .leading, to: .trailing)
                edge(.trailing, from: .trailing, to: .leading)
            }
            .opacity(Glow.opacity(at: context.date.timeIntervalSince(start)))
        }
        .ignoresSafeArea()
    }

    /// A band along one screen edge: full colour at the border, clear towards the centre.
    private func edge(_ side: Edge, from start: UnitPoint, to end: UnitPoint) -> some View {
        let gradient = LinearGradient(colors: [color, color.opacity(0)], startPoint: start, endPoint: end)
        let horizontal = side == .top || side == .bottom
        return
            gradient
            .frame(width: horizontal ? nil : Self.bandWidth, height: horizontal ? Self.bandWidth : nil)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: Alignment(side))
    }

    private static let bandWidth: CGFloat = 40
}

extension Alignment {
    fileprivate init(_ edge: Edge) {
        switch edge {
        case .top: self = .top
        case .bottom: self = .bottom
        case .leading: self = .leading
        case .trailing: self = .trailing
        }
    }
}
