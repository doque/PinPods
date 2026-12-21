import AppKit
import SwiftUI
import Testing
@testable import ToolbarAirPodsKit

/// Draws the settings offscreen with sample devices. Run by scripts/screenshots.sh.
@MainActor
struct SettingsScreenshot {
    nonisolated static let folder = ProcessInfo.processInfo.environment["SCREENSHOT_DIR"]

    @Test(.enabled(if: folder != nil), arguments: ["light", "dark"])
    func render(appearance: String) throws {
        let folder = try #require(Self.folder)
        let defaults = try #require(UserDefaults(suiteName: "toolbar-airpods-screenshot"))
        defaults.removePersistentDomain(forName: "toolbar-airpods-screenshot")
        let model = AppModel(
            audio: FakeAudio([.speakers, .builtInMic, .airPods, .airPodsMic, .usbMic], output: 3, input: 6),
            bluetooth: FakeBluetooth(), loginItem: FakeLoginItem(), defaults: defaults)

        let view = NSHostingView(rootView: SettingsView(model: model)
            .background(Color(nsColor: .windowBackgroundColor), in: .rect(cornerRadius: 14)))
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
        try png.write(to: URL(filePath: folder).appending(path: "settings-\(appearance).png"))
    }
}
