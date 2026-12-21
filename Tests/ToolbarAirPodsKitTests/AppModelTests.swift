import Foundation
import Testing
@testable import ToolbarAirPodsKit

/// Serialized because the tests share one defaults suite.
@Suite(.serialized)
@MainActor
struct AppModelTests {
    let bluetooth = FakeBluetooth()
    let loginItem = FakeLoginItem()
    let defaults: UserDefaults

    init() throws {
        defaults = try #require(UserDefaults(suiteName: "toolbar-airpods-tests"))
        defaults.removePersistentDomain(forName: "toolbar-airpods-tests")
    }

    func model(_ audio: FakeAudio) -> AppModel {
        AppModel(audio: audio, bluetooth: bluetooth, loginItem: loginItem, defaults: defaults,
                 connectTimeout: .milliseconds(500), settleTime: .zero)
    }

    @Test func automaticSwitchesOutputAndInput() async {
        let audio = FakeAudio([.speakers, .airPods, .airPodsMic, .builtInMic, .usbMic], output: 1, input: 4)
        let model = model(audio)
        #expect(!model.isActive)
        #expect(await model.switchAudio())
        #expect(audio.defaults == [.output: 3, .input: 6])
        #expect(model.isActive)
    }

    @Test func noAirPodsLeavesEverythingAlone() async {
        let audio = FakeAudio([.speakers, .builtInMic, .usbMic], output: 1, input: 2)
        let model = model(audio)
        #expect(await !model.switchAudio())
        #expect(audio.defaults == [.output: 1, .input: 2])
        #expect(model.errorMessage == SwitchError.noAirPods.localizedDescription)
    }

    @Test func connectsChosenDeviceFirst() async {
        let audio = FakeAudio([.speakers, .builtInMic], output: 1, input: 2)
        bluetooth.onConnect = { _ in audio.list += [.airPods, .airPodsMic] }
        let model = model(audio)
        model.outputChoice = SavedDevice(key: AudioDevice.airPods.key, name: "My AirPods Pro")
        #expect(await model.switchAudio())
        #expect(bluetooth.connected == ["AA-BB-CC-DD-EE-01"])
        #expect(audio.defaults == [.output: 3, .input: 2])
    }

    @Test func unreachableDeviceReportsError() async {
        let audio = FakeAudio([.speakers], output: 1)
        let model = model(audio)
        model.outputChoice = SavedDevice(key: AudioDevice.airPods.key, name: "My AirPods Pro")
        #expect(await !model.switchAudio())
        #expect(model.errorMessage == SwitchError.unreachable("My AirPods Pro").localizedDescription)
        #expect(!model.isSwitching)
    }

    @Test func missingWiredDeviceIsNotConnectedOverBluetooth() async {
        let model = model(FakeAudio([.speakers], output: 1))
        model.outputChoice = SavedDevice(key: "usb-dac", name: "DAC")
        #expect(await !model.switchAudio())
        #expect(bluetooth.connected.isEmpty)
    }

    @Test func missingInputFallsBackToAutomatic() async {
        let audio = FakeAudio([.airPods, .builtInMic], input: 4)
        let model = model(audio)
        model.inputChoice = SavedDevice(key: "usb-mic", name: "USB Microphone")
        #expect(await model.switchAudio())
        #expect(audio.defaults == [.output: 3, .input: 2])
    }

    @Test func coreAudioFailureIsReported() async {
        let audio = FakeAudio([.airPods])
        audio.error = .coreAudio(-50)
        let model = model(audio)
        #expect(await !model.switchAudio())
        #expect(model.errorMessage != nil)
    }

    @Test func choicesSurviveRelaunch() {
        let audio = FakeAudio([.airPods, .usbMic])
        model(audio).inputChoice = SavedDevice(key: "usb-mic", name: "USB Microphone")
        let relaunched = model(audio)
        #expect(relaunched.inputChoice?.name == "USB Microphone")
        #expect(relaunched.outputChoice == nil)
        relaunched.inputChoice = nil
        #expect(model(audio).inputChoice == nil)
    }

    @Test func pairedDevicesAreListedOnce() {
        bluetooth.paired = [
            PairedDevice(key: "AA-BB-CC-DD-EE-01", name: "My AirPods Pro", hasMicrophone: true),
            PairedDevice(key: "AA-BB-CC-DD-EE-09", name: "Old AirPods", hasMicrophone: true),
            PairedDevice(key: "AA-BB-CC-DD-EE-0A", name: "Kitchen Speaker", hasMicrophone: false),
        ]
        let model = model(FakeAudio([.airPods, .airPodsMic, .speakers]))
        model.refresh()
        #expect(model.connectedOptions(.output).map(\.device.name) == ["MacBook Pro Speakers", "My AirPods Pro"])
        #expect(model.disconnectedOptions(.output).map(\.device.name) == ["Kitchen Speaker", "Old AirPods"])
        #expect(model.disconnectedOptions(.input).map(\.device.name) == ["Old AirPods"])
    }

    @Test func chosenDeviceStaysListedWhileAway() {
        let model = model(FakeAudio([.speakers]))
        model.outputChoice = SavedDevice(key: "usb-dac", name: "DAC")
        #expect(model.disconnectedOptions(.output).map(\.device.name) == ["DAC"])
    }

    @Test func followsDeviceChanges() {
        let audio = FakeAudio([.speakers], output: 1)
        let model = model(audio)
        audio.list.append(.airPods)
        audio.defaults[.output] = 3
        audio.onChange?()
        #expect(model.isActive)
        #expect(model.currentOutputName == "My AirPods Pro")
    }

    @Test func togglesLoginItem() {
        let model = model(FakeAudio([]))
        model.launchesAtLogin = true
        #expect(loginItem.isEnabled)
        model.launchesAtLogin = false
        #expect(!loginItem.isEnabled)
    }
}
