import SwiftUI

struct SettingsView: View {
    @Bindable var model: AppModel
    @Environment(\.openURL) private var openURL

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            SettingsHeader(isActive: model.isActive, outputName: model.currentOutputName)

            if let message = model.errorMessage {
                Label(message, systemImage: "exclamationmark.triangle.fill")
                    .font(.subheadline)
                    .symbolRenderingMode(.multicolor)
                    .fixedSize(horizontal: false, vertical: true)
            }

            DevicePicker(
                title: "Output",
                caption: outputCaption,
                connected: model.connectedOptions(.output),
                disconnected: model.disconnectedOptions(.output),
                selection: $model.outputChoice
            )
            DevicePicker(
                title: "Input",
                caption: inputCaption,
                connected: model.connectedOptions(.input),
                disconnected: model.disconnectedOptions(.input),
                selection: $model.inputChoice
            )

            if model.bluetoothAccess != .allowed {
                Button(bluetoothButtonTitle, systemImage: "plus.circle", action: allowBluetooth)
                    .buttonStyle(.link)
                    .help("Needs Bluetooth access to list paired devices and connect them")
            }

            Divider()

            Toggle(isOn: $model.launchesAtLogin) {
                Text("Launch at login")
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
            .toggleStyle(.switch)
            .controlSize(.small)

            Divider()

            HStack {
                Text("Click the icon to switch, right-click for settings.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer()
                Button("Quit", action: quit)
                    .keyboardShortcut("q")
                    .controlSize(.small)
            }
        }
        .padding(16)
        .frame(width: 300)
    }

    private var bluetoothButtonTitle: String {
        if model.bluetoothAccess == .denied { return "Allow Bluetooth in System Settings…" }
        return model.missingChoice(.output).map { "Allow Bluetooth to reconnect \($0.name)…" }
            ?? "Show disconnected AirPods…"
    }

    private var outputCaption: String {
        if model.missingChoice(.output) != nil { return "Not connected. Click the menu bar icon to reconnect." }
        if model.outputChoice != nil { return "Connected" }
        return model.automaticDevice(.output).map { "Connected AirPods: \($0.name)" }
            ?? "Uses your AirPods once they’re connected."
    }

    private var inputCaption: String {
        if model.missingChoice(.input) != nil {
            return "Not connected. Using \(model.automaticDevice(.input)?.name ?? "the current microphone") until it’s back."
        }
        if model.inputChoice != nil { return "Connected" }
        guard let device = model.automaticDevice(.input) else { return "Leaves the microphone unchanged." }
        return device.isExternalMicrophone
            ? "External mic: \(device.name)"
            : "No external mic, so \(device.name)"
    }

    private func allowBluetooth() {
        if model.bluetoothAccess == .notAsked {
            model.requestBluetoothAccess()
        } else if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Bluetooth") {
            openURL(url)
        }
    }

    private func quit() { NSApp.terminate(nil) }
}
