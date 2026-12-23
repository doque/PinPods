import AppKit
import Observation
import SwiftUI

/// The menu bar icon: click switches audio, right-click (or Control-/Option-click) opens settings.
@MainActor
final class StatusItemController: NSObject {
    private let model: AppModel
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.squareLength)
    private let icon = NSImage(systemSymbolName: "airpods.pro", accessibilityDescription: "PinPods")
    private let checkmark = NSImage(systemSymbolName: "checkmark", accessibilityDescription: "Switched")
    private var confirmation: Task<Void, Never>?

    // Built on first use, so a login launch stays light.
    private lazy var popover: NSPopover = {
        let popover = NSPopover()
        popover.behavior = .transient
        let host = NSHostingController(rootView: SettingsView(model: model))
        host.sizingOptions = .preferredContentSize
        popover.contentViewController = host
        return popover
    }()

    init(model: AppModel) {
        self.model = model
        super.init()
        guard let button = statusItem.button else { return }
        button.image = icon
        button.target = self
        button.action = #selector(clicked)
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        observeModel()
    }

    func showSettings() {
        guard let button = statusItem.button, !popover.isShown else { return }
        model.refresh()
        // Without activation a transient popover ignores clicks in other apps and can't take keys.
        NSApp.activate()
        popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
        popover.contentViewController?.view.window?.makeKey()
    }

    @objc private func clicked() {
        let event = NSApp.currentEvent
        let wantsSettings = event?.type == .rightMouseUp
            || event?.modifierFlags.isDisjoint(with: [.control, .option]) == false
        if popover.isShown {
            popover.performClose(nil)
        } else if wantsSettings {
            showSettings()
        } else {
            Task { await switchAudio() }
        }
    }

    private func switchAudio() async {
        guard !model.isSwitching else { return }
        if await model.switchAudio() {
            confirm()
        } else {
            // A checkmark left from the click before would contradict the message.
            confirmation?.cancel()
            statusItem.button?.image = icon
            showSettings()
        }
    }

    /// Shows a checkmark for a moment, so a click is answered even if nothing had to change.
    private func confirm() {
        confirmation?.cancel()
        statusItem.button?.image = checkmark
        confirmation = Task { [weak self] in
            try? await Task.sleep(for: .seconds(0.9))
            guard !Task.isCancelled else { return }
            self?.statusItem.button?.image = self?.icon
        }
    }

    private func observeModel() {
        withObservationTracking {
            update(isActive: model.isActive, isSwitching: model.isSwitching, output: model.currentOutputName)
        } onChange: { [weak self] in
            // Fires before the value changes, so read it on the next turn.
            Task { @MainActor in self?.observeModel() }
        }
    }

    private func update(isActive: Bool, isSwitching: Bool, output: String?) {
        guard let button = statusItem.button else { return }
        // Dimmed while sound plays somewhere else.
        button.appearsDisabled = !isActive && !isSwitching
        button.toolTip = if isSwitching {
            "Connecting…"
        } else {
            output.map { "Playing on \($0)" }
        }
        pulse(isSwitching)
    }

    private func pulse(_ on: Bool) {
        let key = "pulse"
        guard let button = statusItem.button else { return }
        guard on, !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion else {
            button.layer?.removeAnimation(forKey: key)
            return
        }
        button.wantsLayer = true
        let animation = CABasicAnimation(keyPath: "opacity")
        animation.fromValue = 1
        animation.toValue = 0.35
        animation.duration = 0.6
        animation.autoreverses = true
        animation.repeatCount = .infinity
        button.layer?.add(animation, forKey: key)
    }
}
