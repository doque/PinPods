import AppKit

@MainActor
public final class AppDelegate: NSObject, NSApplicationDelegate {
    private var statusItem: StatusItemController?

    public func applicationDidFinishLaunching(_ notification: Notification) {
        let model = AppModel(audio: CoreAudioHardware(), bluetooth: SystemBluetooth(), loginItem: SystemLoginItem())
        let statusItem = StatusItemController(model: model)
        self.statusItem = statusItem

        // A menu bar icon alone doesn't explain itself, so show the settings once.
        let key = "hasLaunched"
        if !UserDefaults.standard.bool(forKey: key) {
            UserDefaults.standard.set(true, forKey: key)
            // The status item has no position until the menu bar has laid it out.
            Task {
                try? await Task.sleep(for: .milliseconds(300))
                statusItem.showSettings()
            }
        }
    }

    /// Opening the app again shows the settings, for when the icon is hidden behind the notch.
    public func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows: Bool) -> Bool {
        statusItem?.showSettings()
        return false
    }
}
