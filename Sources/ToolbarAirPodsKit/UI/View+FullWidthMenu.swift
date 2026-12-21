import SwiftUI

extension View {
    /// Stretches a menu picker to the available width where macOS supports it.
    @ViewBuilder
    func fullWidthMenu() -> some View {
        if #available(macOS 26, *) {
            buttonSizing(.flexible)
        } else {
            frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
