import SwiftUI

struct DeviceLabel: View {
    let option: DeviceOption

    var body: some View {
        Label(option.device.name, systemImage: option.symbol)
            .tag(SavedDevice?.some(option.device))
    }
}
