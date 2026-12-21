import CoreAudio

/// The parts of Core Audio the app needs, so tests can stand in for real hardware.
@MainActor
protocol AudioHardware: AnyObject {
    /// Called when devices come or go, or when a default device changes.
    var onChange: (() -> Void)? { get set }
    func devices() -> [AudioDevice]
    func defaultDevice(_ direction: AudioDirection) -> AudioObjectID?
    func setDefaultDevice(_ id: AudioObjectID, _ direction: AudioDirection) throws
}
