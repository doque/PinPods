import SwiftUI

struct DevicePicker: View {
    let title: LocalizedStringKey
    let caption: String
    let connected: [DeviceOption]
    let disconnected: [DeviceOption]
    @Binding var selection: SavedDevice?

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.headline)
                .accessibilityHidden(true)
            Picker(title, selection: $selection) {
                Label("Automatic", systemImage: "wand.and.sparkles")
                    .tag(SavedDevice?.none)
                Section("Connected") {
                    ForEach(connected) { DeviceLabel(option: $0) }
                }
                if !disconnected.isEmpty {
                    Section("Not Connected") {
                        ForEach(disconnected) { DeviceLabel(option: $0) }
                    }
                }
            }
            .labelsHidden()
            .pickerStyle(.menu)
            .fullWidthMenu()
            Text(caption)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}
