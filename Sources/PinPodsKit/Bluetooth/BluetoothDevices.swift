/// Paired Bluetooth devices, so tests can stand in for the real ones.
@MainActor
protocol BluetoothDevices: AnyObject {
    /// Called when the user answers the Bluetooth permission prompt.
    var onAccessChange: (() -> Void)? { get set }
    var access: BluetoothAccess { get }
    var isPoweredOn: Bool { get }
    func requestAccess()
    func pairedAudioDevices() -> [PairedDevice]
    /// Starts connecting and returns at once; the device then appears in Core Audio.
    func connect(key: String)
}
