import CoreBluetooth
import IOBluetooth

@MainActor
final class SystemBluetooth: NSObject, BluetoothDevices {
    var onAccessChange: (() -> Void)?

    /// Only created to show the permission prompt; IOBluetooth has no call for that.
    private var central: CBCentralManager?

    var access: BluetoothAccess {
        switch CBManager.authorization {
        case .allowedAlways: .allowed
        case .notDetermined: .notAsked
        default: .denied
        }
    }

    var isPoweredOn: Bool {
        IOBluetoothHostController.default()?.powerState != kBluetoothHCIPowerStateOFF
    }

    func requestAccess() {
        central = CBCentralManager(delegate: self, queue: .main)
    }

    func pairedAudioDevices() -> [PairedDevice] {
        // Touching IOBluetooth without permission would show the prompt unasked.
        guard access == .allowed else { return [] }
        let paired = IOBluetoothDevice.pairedDevices() as? [IOBluetoothDevice] ?? []
        return paired.compactMap { device in
            guard device.deviceClassMajor == UInt32(kBluetoothDeviceClassMajorAudio),
                  let address = device.addressString
            else { return nil }
            let headsets = [
                kBluetoothDeviceClassMinorAudioHeadset,
                kBluetoothDeviceClassMinorAudioHandsFree,
                kBluetoothDeviceClassMinorAudioHeadphones,
            ]
            let key = address.uppercased().replacing(":", with: "-")
            return PairedDevice(
                key: key,
                name: device.name ?? key,
                hasMicrophone: headsets.contains { UInt32($0) == device.deviceClassMinor }
            )
        }
    }

    func connect(key: String) {
        guard access == .allowed, let device = IOBluetoothDevice(addressString: key) else { return }
        // Passing a target makes this asynchronous; with nil it would block the main thread.
        _ = device.openConnection(self)
    }

    /// Required by `openConnection`. The outcome that matters is the device showing up in Core Audio.
    @objc func connectionComplete(_ device: IOBluetoothDevice, status: IOReturn) {}
}

extension SystemBluetooth: @preconcurrency CBCentralManagerDelegate {
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        onAccessChange?()
        if access != .notAsked { self.central = nil }
    }
}
