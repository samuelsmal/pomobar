import AppKit
import PomobarCore

/// Receives `pomobar://` links (for example from an Alfred Custom Search).
/// It owns the model, because a link can arrive before any menu is shown.
@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let model = AppModel()

    func application(_ application: NSApplication, open urls: [URL]) {
        for url in urls {
            if let command = Command(url: url) { model.apply(command) }
        }
    }
}
