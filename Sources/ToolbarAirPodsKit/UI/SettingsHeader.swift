import SwiftUI

struct SettingsHeader: View {
    let isActive: Bool
    let outputName: String?

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "airpods.pro")
                .font(.title2)
                .foregroundStyle(isActive ? AnyShapeStyle(.white) : AnyShapeStyle(.secondary))
                .frame(width: 40, height: 40)
                .background(isActive ? AnyShapeStyle(.tint) : AnyShapeStyle(.quaternary), in: .circle)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text("Toolbar AirPods")
                    .font(.headline)
                Text(outputName.map { "Playing on \($0)" } ?? "No output device")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
            }
        }
        .accessibilityElement(children: .combine)
    }
}
