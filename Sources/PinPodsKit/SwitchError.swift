import Foundation

enum SwitchError: LocalizedError, Equatable {
    case noAirPods
    case notConnected(String)
    case unreachable(String)
    case bluetoothAccess(String)
    case bluetoothOff(String)
    case didNotSwitch(String)
    case coreAudio(OSStatus)

    var errorDescription: String? {
        switch self {
        case .noAirPods: "No AirPods are connected. To reconnect a pair with one click, choose it under Output."
        case .notConnected(let name): "\(name) isn’t connected. Plug it in and try again."
        case .unreachable(let name): "Couldn’t reach \(name). Take it out of its case and check that no other device is using it."
        case .bluetoothAccess(let name): "\(name) isn’t connected, and PinPods needs Bluetooth access to reconnect it."
        case .bluetoothOff(let name): "\(name) isn’t connected because Bluetooth is off."
        case .didNotSwitch(let name): "\(name) is connected, but macOS didn’t move the sound to it. Try again."
        case .coreAudio(let status): "macOS refused to switch the device (error \(status))."
        }
    }
}
