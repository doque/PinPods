import CoreAudio
import Foundation

@MainActor
final class CoreAudioHardware: AudioHardware {
    var onChange: (() -> Void)?

    private let system = AudioObjectID(kAudioObjectSystemObject)

    init() {
        for selector in [
            kAudioHardwarePropertyDevices,
            kAudioHardwarePropertyDefaultOutputDevice,
            kAudioHardwarePropertyDefaultInputDevice,
        ] {
            var address = Self.address(selector)
            // Listeners live as long as the app, so they are never removed.
            AudioObjectAddPropertyListenerBlock(system, &address, .main) { [weak self] _, _ in
                MainActor.assumeIsolated { self?.onChange?() }
            }
        }
    }

    func devices() -> [AudioDevice] {
        var address = Self.address(kAudioHardwarePropertyDevices)
        var size: UInt32 = 0
        guard AudioObjectGetPropertyDataSize(system, &address, 0, nil, &size) == noErr, size > 0 else { return [] }
        var ids = [AudioObjectID](repeating: 0, count: Int(size) / MemoryLayout<AudioObjectID>.stride)
        guard AudioObjectGetPropertyData(system, &address, 0, nil, &size, &ids) == noErr else { return [] }
        // The list can shrink between the two calls.
        return ids.prefix(Int(size) / MemoryLayout<AudioObjectID>.stride).compactMap(device)
    }

    func defaultDevice(_ direction: AudioDirection) -> AudioObjectID? {
        let id = number(system, Self.defaultSelector(direction))
        return id == kAudioObjectUnknown ? nil : id
    }

    func setDefaultDevice(_ id: AudioObjectID, _ direction: AudioDirection) throws {
        var address = Self.address(Self.defaultSelector(direction))
        var id = id
        let status = AudioObjectSetPropertyData(
            system, &address, 0, nil, UInt32(MemoryLayout<AudioObjectID>.size), &id
        )
        guard status == noErr else { throw SwitchError.coreAudio(status) }
    }

    private func device(_ id: AudioObjectID) -> AudioDevice? {
        guard let uid = string(id, kAudioDevicePropertyDeviceUID),
              // Made by the system for apps that record and play at once; not something to pick.
              !uid.hasPrefix("CADefaultDeviceAggregate"),
              number(id, kAudioDevicePropertyIsHidden) != 1
        else { return nil }
        return AudioDevice(
            id: id,
            uid: uid,
            name: string(id, kAudioObjectPropertyName) ?? uid,
            transport: number(id, kAudioDevicePropertyTransportType) ?? kAudioDeviceTransportTypeUnknown,
            modelUID: string(id, kAudioDevicePropertyModelUID) ?? "",
            hasInput: hasStreams(id, kAudioObjectPropertyScopeInput),
            hasOutput: hasStreams(id, kAudioObjectPropertyScopeOutput)
        )
    }

    private func hasStreams(_ id: AudioObjectID, _ scope: AudioObjectPropertyScope) -> Bool {
        var address = Self.address(kAudioDevicePropertyStreams, scope)
        var size: UInt32 = 0
        return AudioObjectGetPropertyDataSize(id, &address, 0, nil, &size) == noErr && size > 0
    }

    private func number(_ id: AudioObjectID, _ selector: AudioObjectPropertySelector) -> UInt32? {
        var address = Self.address(selector)
        var value: UInt32 = 0
        var size = UInt32(MemoryLayout<UInt32>.size)
        return AudioObjectGetPropertyData(id, &address, 0, nil, &size, &value) == noErr ? value : nil
    }

    private func string(_ id: AudioObjectID, _ selector: AudioObjectPropertySelector) -> String? {
        var address = Self.address(selector)
        var value: Unmanaged<CFString>?
        var size = UInt32(MemoryLayout<Unmanaged<CFString>?>.size)
        guard AudioObjectGetPropertyData(id, &address, 0, nil, &size, &value) == noErr else { return nil }
        return value?.takeRetainedValue() as String?
    }

    private static func defaultSelector(_ direction: AudioDirection) -> AudioObjectPropertySelector {
        switch direction {
        case .output: kAudioHardwarePropertyDefaultOutputDevice
        case .input: kAudioHardwarePropertyDefaultInputDevice
        }
    }

    private static func address(
        _ selector: AudioObjectPropertySelector,
        _ scope: AudioObjectPropertyScope = kAudioObjectPropertyScopeGlobal
    ) -> AudioObjectPropertyAddress {
        AudioObjectPropertyAddress(mSelector: selector, mScope: scope, mElement: kAudioObjectPropertyElementMain)
    }
}
