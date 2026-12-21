import Foundation

enum SwitchError: LocalizedError, Equatable {
    case noAirPods
    case notConnected(String)
    case unreachable(String)
    case bluetoothAccess(String)
    case coreAudio(OSStatus)

    var errorDescription: String? {
        switch self {
        case .noAirPods: "No AirPods connected. Open the case, or choose a device below."
        case .notConnected(let name): "\(name) isn’t connected."
        case .unreachable(let name): "Couldn’t connect to \(name). Is it nearby and out of its case?"
        case .bluetoothAccess(let name): "Allow Bluetooth access so \(name) can be connected."
        case .coreAudio(let status): "macOS refused to switch the device (error \(status))."
        }
    }
}
