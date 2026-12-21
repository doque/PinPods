import Testing
@testable import ToolbarAirPodsKit

struct AutomaticSelectionTests {
    @Test func outputPicksConnectedAirPods() {
        let device = AutomaticSelection.device(for: .output, in: [.speakers, .airPodsMic, .airPods], current: 1)
        #expect(device == .airPods)
    }

    @Test func outputKeepsThePairAlreadyPlaying() {
        let device = AutomaticSelection.device(for: .output, in: [.airPods, .otherAirPods], current: 5)
        #expect(device == .otherAirPods)
    }

    @Test func outputIsEmptyWithoutAirPods() {
        #expect(AutomaticSelection.device(for: .output, in: [.speakers, .usbMic], current: 1) == nil)
    }

    @Test func inputPrefersExternalMic() {
        let all: [AudioDevice] = [.virtualMic, .airPodsMic, .builtInMic, .usbMic]
        #expect(AutomaticSelection.device(for: .input, in: all, current: 4) == .usbMic)
    }

    @Test func inputFallsBackToBuiltInMic() {
        let all: [AudioDevice] = [.virtualMic, .airPodsMic, .builtInMic]
        #expect(AutomaticSelection.device(for: .input, in: all, current: 4) == .builtInMic)
    }

    @Test func inputIsEmptyWithoutPhysicalMic() {
        #expect(AutomaticSelection.device(for: .input, in: [.virtualMic, .airPodsMic], current: 4) == nil)
    }
}
