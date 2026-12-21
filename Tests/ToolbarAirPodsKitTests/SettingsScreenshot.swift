import AppKit
import SwiftUI
import Testing
@testable import ToolbarAirPodsKit

/// Draws the settings offscreen with sample devices. Run by scripts/screenshots.sh.
@MainActor
struct SettingsScreenshot {
    nonisolated static let folder = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"]

    @Test(.enabled(if: folder != nil), arguments: ["light", "dark"], ["automatic", "custom"])
    func render(appearance: String, variant: String) throws {
        let folder = try #require(Self.folder)
        let defaults = try #require(UserDefaults(suiteName: "toolbar-airpods-screenshot"))
        defaults.removePersistentDomain(forName: "toolbar-airpods-screenshot")
        let model = AppModel(
            audio: FakeAudio([.speakers, .builtInMic, .airPods, .airPodsMic, .usbMic], output: 3, input: 6),
            bluetooth: FakeBluetooth(), loginItem: FakeLoginItem(), defaults: defaults)
        if variant == "custom" {
            model.outputChoice = SavedDevice(key: "AA-BB-CC-DD-EE-09", name: "AirPods Max")
            model.inputChoice = SavedDevice(key: AudioDevice.builtInMic.key, name: "MacBook Pro Microphone")
            model.launchesAtLogin = true
        }

        let view = NSHostingView(rootView: SettingsView(model: model)
            .background {
                RoundedRectangle(cornerRadius: 14)
                    .fill(Color(nsColor: .windowBackgroundColor))
                    .strokeBorder(.separator)
                    .shadow(color: .black.opacity(0.25), radius: 12, y: 5)
            }
            .padding(24))
        // Never ordered front: the window only gives the view an appearance and a scale.
        let window = NSWindow(contentRect: .init(origin: .zero, size: view.fittingSize),
                              styleMask: .borderless, backing: .buffered, defer: false)
        window.appearance = NSAppearance(named: appearance == "dark" ? .darkAqua : .aqua)
        window.backgroundColor = .clear
        window.isOpaque = false
        window.contentView = view
        view.layoutSubtreeIfNeeded()

        let size = view.bounds.size
        let rep = try #require(NSBitmapImageRep(
            bitmapDataPlanes: nil, pixelsWide: Int(size.width * 2), pixelsHigh: Int(size.height * 2),
            bitsPerSample: 8, samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
            colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0))
        rep.size = size
        view.cacheDisplay(in: view.bounds, to: rep)
        let png = try #require(rep.representation(using: .png, properties: [:]))
        try png.write(to: URL(filePath: folder).appending(path: "settings-\(variant)-\(appearance).png"))
    }
}
