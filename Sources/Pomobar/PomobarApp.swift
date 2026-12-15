import AppKit
import SwiftUI

@main
struct PomobarApp: App {
    @NSApplicationDelegateAdaptor private var delegate: AppDelegate
    private var model: AppModel { delegate.model }

    var body: some Scene {
        MenuBarExtra {
            Text(model.statusLine)
            Divider()
            Button(model.state.isRunning ? "Pause" : "Start") { model.toggle() }
            Button("Skip phase") { model.skip() }
            Button("Reset") { model.reset() }
            Menu("Custom timer") {
                ForEach([5, 10, 15, 30, 45, 60], id: \.self) { minutes in
                    Button("\(minutes) min") { model.startCustom(minutes: minutes) }
                }
                Divider()
                Button("Other…") { model.askCustomMinutes() }
            }
            Divider()
            Button("Quit") { NSApp.terminate(nil) }
        } label: {
            Image(nsImage: barImage(model.state.appearance(flashOn: model.flashOn)))
        }
    }
}
