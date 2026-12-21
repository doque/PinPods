import CoreAudio

/// What "Automatic" means for each direction.
enum AutomaticSelection {
    static func device(
        for direction: AudioDirection, in devices: [AudioDevice], current: AudioObjectID?
    ) -> AudioDevice? {
        switch direction {
        case .output:
            // With two pairs connected, keep the one already playing.
            preferred(devices.filter(\.isAirPods), current: current)
        case .input:
            // Without an external mic, the built-in one beats the AirPods mic: using that one makes
            // macOS drop AirPods playback to call quality.
            preferred(devices.filter(\.isExternalMicrophone), current: current)
                ?? devices.first { $0.hasInput && $0.isBuiltIn }
        }
    }

    private static func preferred(_ candidates: [AudioDevice], current: AudioObjectID?) -> AudioDevice? {
        candidates.first { $0.id == current } ?? candidates.first
    }
}
