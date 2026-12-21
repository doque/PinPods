import CoreAudio

/// A device Core Audio currently offers. Bluetooth headsets show up as two of these, one per direction.
struct AudioDevice: Identifiable, Hashable, Sendable {
    let id: AudioObjectID
    let uid: String
    let name: String
    let transport: UInt32
    var modelUID = ""
    var hasInput = false
    var hasOutput = false

    /// Stable identity across reconnects. Bluetooth UIDs look like "AA-BB-CC-DD-EE-FF:output";
    /// dropping the suffix gives both directions, and the paired device, the same key.
    var key: String {
        isBluetooth ? String(uid.prefix { $0 != ":" }).uppercased() : uid
    }

    var isBluetooth: Bool {
        transport == kAudioDeviceTransportTypeBluetooth || transport == kAudioDeviceTransportTypeBluetoothLE
    }

    var isBuiltIn: Bool { transport == kAudioDeviceTransportTypeBuiltIn }

    /// Bluetooth model UIDs are "<product> <vendor>" in hex; 4c is Apple. Beats headphones match too.
    var isAirPods: Bool {
        isBluetooth && hasOutput && (modelUID.hasSuffix(" 4c") || name.localizedStandardContains("AirPods"))
    }

    /// A physical microphone plugged into the Mac, not a virtual, wireless or iPhone one.
    var isExternalMicrophone: Bool {
        let wired = [
            kAudioDeviceTransportTypeUSB, kAudioDeviceTransportTypeThunderbolt,
            kAudioDeviceTransportTypeFireWire, kAudioDeviceTransportTypePCI,
        ]
        return hasInput && wired.contains(transport)
    }

    func supports(_ direction: AudioDirection) -> Bool {
        switch direction {
        case .output: hasOutput
        case .input: hasInput
        }
    }
}
