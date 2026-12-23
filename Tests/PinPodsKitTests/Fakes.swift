import CoreAudio
@testable import PinPodsKit

@MainActor
final class FakeAudio: AudioHardware {
    var onChange: (() -> Void)?
    var list: [AudioDevice]
    var defaults: [AudioDirection: AudioObjectID]
    var error: SwitchError?
    var ignoresChanges = false

    init(_ list: [AudioDevice], output: AudioObjectID? = nil, input: AudioObjectID? = nil) {
        self.list = list
        defaults = [:]
        defaults[.output] = output
        defaults[.input] = input
    }

    func devices() -> [AudioDevice] { list }
    func defaultDevice(_ direction: AudioDirection) -> AudioObjectID? { defaults[direction] }
    func setDefaultDevice(_ id: AudioObjectID, _ direction: AudioDirection) throws {
        if let error { throw error }
        if !ignoresChanges { defaults[direction] = id }
    }
}

@MainActor
final class FakeBluetooth: BluetoothDevices {
    var onAccessChange: (() -> Void)?
    var access = BluetoothAccess.allowed
    var paired: [PairedDevice] = []
    var isPoweredOn = true
    var answer: BluetoothAccess?
    var onConnect: ((String) -> Void)?
    private(set) var connected: [String] = []

    func requestAccess() {
        if let answer { access = answer }
        onAccessChange?()
    }
    func pairedAudioDevices() -> [PairedDevice] { paired }
    func connect(key: String) {
        connected.append(key)
        onConnect?(key)
    }
}

@MainActor
final class FakeLoginItem: LoginItem {
    var isEnabled = false
    func setEnabled(_ enabled: Bool) throws { isEnabled = enabled }
}

extension AudioDevice {
    static let speakers = AudioDevice(
        id: 1, uid: "BuiltInSpeakerDevice", name: "MacBook Pro Speakers",
        transport: kAudioDeviceTransportTypeBuiltIn, hasOutput: true)
    static let builtInMic = AudioDevice(
        id: 2, uid: "BuiltInMicrophoneDevice", name: "MacBook Pro Microphone",
        transport: kAudioDeviceTransportTypeBuiltIn, hasInput: true)
    static let airPods = AudioDevice(
        id: 3, uid: "AA-BB-CC-DD-EE-01:output", name: "AirPods Pro",
        transport: kAudioDeviceTransportTypeBluetooth, modelUID: "2027 4c", hasOutput: true)
    static let airPodsMic = AudioDevice(
        id: 4, uid: "AA-BB-CC-DD-EE-01:input", name: "AirPods Pro",
        transport: kAudioDeviceTransportTypeBluetooth, modelUID: "2027 4c", hasInput: true)
    static let otherAirPods = AudioDevice(
        id: 5, uid: "AA-BB-CC-DD-EE-02:output", name: "Studio Pair",
        transport: kAudioDeviceTransportTypeBluetooth, modelUID: "2014 4c", hasOutput: true)
    static let usbMic = AudioDevice(
        id: 6, uid: "usb-mic", name: "USB Microphone",
        transport: kAudioDeviceTransportTypeUSB, hasInput: true)
    static let virtualMic = AudioDevice(
        id: 7, uid: "virtual-mic", name: "Virtual Mix",
        transport: kAudioDeviceTransportTypeVirtual, hasInput: true)
}
