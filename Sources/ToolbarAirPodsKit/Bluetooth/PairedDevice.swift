/// A paired Bluetooth audio device, connected or not.
struct PairedDevice: Hashable, Sendable {
    /// Upper-case address with dashes, as in `AudioDevice.key`.
    let key: String
    let name: String
    let hasMicrophone: Bool
}
