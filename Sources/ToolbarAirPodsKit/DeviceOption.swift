import CoreAudio

/// One row in a device menu.
struct DeviceOption: Identifiable, Equatable, Sendable {
    let device: SavedDevice
    let symbol: String
    let isConnected: Bool

    var id: String { device.key }

    init(_ audio: AudioDevice, direction: AudioDirection) {
        device = SavedDevice(key: audio.key, name: audio.name)
        isConnected = true
        symbol = switch audio.transport {
        case kAudioDeviceTransportTypeBluetooth, kAudioDeviceTransportTypeBluetoothLE:
            Self.headphoneSymbol(audio.name, isApple: audio.modelUID.hasSuffix(" 4c"))
        case kAudioDeviceTransportTypeBuiltIn: "laptopcomputer"
        case kAudioDeviceTransportTypeHDMI, kAudioDeviceTransportTypeDisplayPort: "display"
        case kAudioDeviceTransportTypeContinuityCaptureWired, kAudioDeviceTransportTypeContinuityCaptureWireless:
            "iphone"
        case kAudioDeviceTransportTypeAirPlay: "airplayaudio"
        case kAudioDeviceTransportTypeVirtual, kAudioDeviceTransportTypeAggregate: "waveform"
        default: direction == .input ? "mic" : "hifispeaker"
        }
    }

    init(disconnected device: SavedDevice) {
        self.device = device
        isConnected = false
        symbol = Self.headphoneSymbol(device.name, isApple: false)
    }

    private static func headphoneSymbol(_ name: String, isApple: Bool) -> String {
        if name.localizedStandardContains("Max") { return "airpods.max" }
        return isApple || name.localizedStandardContains("Pods") ? "airpods.pro" : "headphones"
    }
}
