import CoreAudio
import Foundation
import Observation

@MainActor
@Observable
final class AppModel {
    /// Nil means Automatic.
    var outputChoice: SavedDevice? {
        didSet {
            save(outputChoice, .output)
            errorMessage = nil
        }
    }

    var inputChoice: SavedDevice? {
        didSet { save(inputChoice, .input) }
    }

    var launchesAtLogin: Bool {
        didSet {
            guard launchesAtLogin != loginItem.isEnabled else { return }
            do {
                try loginItem.setEnabled(launchesAtLogin)
            } catch {
                errorMessage = "Couldn’t change the login item: \(error.localizedDescription)"
            }
            if launchesAtLogin != loginItem.isEnabled { launchesAtLogin = loginItem.isEnabled }
        }
    }

    private(set) var devices: [AudioDevice] = []
    private(set) var paired: [PairedDevice] = []
    private(set) var bluetoothAccess: BluetoothAccess
    private(set) var isSwitching = false
    private(set) var errorMessage: String?

    private var currentOutput: AudioObjectID?
    private var currentInput: AudioObjectID?

    @ObservationIgnored private let audio: any AudioHardware
    @ObservationIgnored private let bluetooth: any BluetoothDevices
    @ObservationIgnored private let loginItem: any LoginItem
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let connectTimeout: Duration
    @ObservationIgnored private let settleTime: Duration
    @ObservationIgnored private let answerTimeout: Duration

    init(
        audio: any AudioHardware,
        bluetooth: any BluetoothDevices,
        loginItem: any LoginItem,
        defaults: UserDefaults = .standard,
        connectTimeout: Duration = .seconds(12),
        settleTime: Duration = .seconds(1),
        answerTimeout: Duration = .seconds(60)
    ) {
        self.audio = audio
        self.bluetooth = bluetooth
        self.loginItem = loginItem
        self.defaults = defaults
        self.connectTimeout = connectTimeout
        self.settleTime = settleTime
        self.answerTimeout = answerTimeout
        outputChoice = Self.load(.output, from: defaults)
        inputChoice = Self.load(.input, from: defaults)
        launchesAtLogin = loginItem.isEnabled
        bluetoothAccess = bluetooth.access
        refreshAudio()
        audio.onChange = { [weak self] in self?.refreshAudio() }
        bluetooth.onAccessChange = { [weak self] in self?.refreshBluetooth() }
    }

    // MARK: - State for the UI

    var currentOutputName: String? { devices.first { $0.id == currentOutput }?.name }

    /// Whether sound already plays where a click would send it.
    var isActive: Bool {
        guard let target = connectedTarget(.output) else { return false }
        return target.id == currentOutput
    }

    /// The chosen device, if it's away. Automatic never is: it only picks from what's connected.
    func missingChoice(_ direction: AudioDirection) -> SavedDevice? {
        guard let choice = choice(direction), connectedTarget(direction) == nil else { return nil }
        return choice
    }

    func connectedOptions(_ direction: AudioDirection) -> [DeviceOption] {
        devices.filter { $0.supports(direction) }
            .map { DeviceOption($0, direction: direction) }
            .sorted { $0.device.name.localizedStandardCompare($1.device.name) == .orderedAscending }
    }

    /// Paired devices that are away, plus the chosen device if nothing else lists it.
    func disconnectedOptions(_ direction: AudioDirection) -> [DeviceOption] {
        let connected = Set(devices.filter { $0.supports(direction) }.map(\.key))
        var away = paired
            .filter { direction == .output || $0.hasMicrophone }
            .map { SavedDevice(key: $0.key, name: $0.name) }
        if let choice = choice(direction), !away.contains(choice) { away.append(choice) }
        return away.filter { !connected.contains($0.key) }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
            .map(DeviceOption.init(disconnected:))
    }

    /// The device Automatic stands for right now.
    func automaticDevice(_ direction: AudioDirection) -> AudioDevice? {
        AutomaticSelection.device(for: direction, in: devices, current: current(direction))
    }

    // MARK: - Actions

    /// Re-reads what can change without a notification. Called when settings open.
    func refresh() {
        refreshAudio()
        refreshBluetooth()
        launchesAtLogin = loginItem.isEnabled
    }

    func requestBluetoothAccess() { bluetooth.requestAccess() }

    /// Sends the Mac's sound to the chosen output and takes the mic from the chosen input.
    /// Returns whether the sound really plays on the chosen output afterwards.
    @discardableResult
    func switchAudio() async -> Bool {
        guard !isSwitching else { return false }
        isSwitching = true
        errorMessage = nil
        defer { isSwitching = false }
        do {
            refreshAudio()
            let output = try await resolveOutput()
            try await setOutput(output)
            if let input = await resolveInput() {
                try audio.setDefaultDevice(input.id, .input)
            }
            refreshAudio()
            return true
        } catch {
            errorMessage = error.localizedDescription
            return false
        }
    }

    /// macOS can accept the change and then not make it, or undo it, so look before reporting success.
    private func setOutput(_ device: AudioDevice) async throws {
        guard device.id != currentOutput else { return }
        try audio.setDefaultDevice(device.id, .output)
        try await Task.sleep(for: min(settleTime, .milliseconds(300)))
        for _ in 0..<10 {
            refreshAudio()
            if currentOutput == device.id { return }
            try await Task.sleep(for: .milliseconds(100))
        }
        throw SwitchError.didNotSwitch(device.name)
    }

    // MARK: - Resolving devices

    private func resolveOutput() async throws -> AudioDevice {
        if let device = connectedTarget(.output) { return device }
        guard let outputChoice else { throw SwitchError.noAirPods }
        return try await connect(outputChoice, .output)
    }

    /// An input that can't be reached falls back to Automatic: the sound has already moved by then.
    private func resolveInput() async -> AudioDevice? {
        if let device = connectedTarget(.input) { return device }
        if let inputChoice, let device = try? await connect(inputChoice, .input) { return device }
        return automaticDevice(.input)
    }

    private func connectedTarget(_ direction: AudioDirection) -> AudioDevice? {
        guard let choice = choice(direction) else { return automaticDevice(direction) }
        return devices.first { $0.key == choice.key && $0.supports(direction) }
    }

    private func connect(_ choice: SavedDevice, _ direction: AudioDirection) async throws -> AudioDevice {
        guard choice.key.wholeMatch(of: /([0-9A-F]{2}-){5}[0-9A-F]{2}/) != nil else {
            throw SwitchError.notConnected(choice.name)
        }
        try await askForBluetooth()
        guard bluetooth.access == .allowed else { throw SwitchError.bluetoothAccess(choice.name) }
        guard bluetooth.isPoweredOn else { throw SwitchError.bluetoothOff(choice.name) }
        bluetooth.connect(key: choice.key)
        let deadline = ContinuousClock.now + connectTimeout
        while ContinuousClock.now < deadline {
            try await Task.sleep(for: .milliseconds(200))
            refreshAudio()
            guard connectedTarget(direction) != nil else { continue }
            // macOS picks its own defaults right after a headset connects; let it finish first.
            try await Task.sleep(for: settleTime)
            refreshAudio()
            if let device = connectedTarget(direction) { return device }
        }
        throw SwitchError.unreachable(choice.name)
    }

    /// Shows the macOS permission prompt if it hasn't been shown, and waits for the answer.
    private func askForBluetooth() async throws {
        guard bluetooth.access == .notAsked else { return }
        bluetooth.requestAccess()
        let deadline = ContinuousClock.now + answerTimeout
        while bluetooth.access == .notAsked, ContinuousClock.now < deadline {
            try await Task.sleep(for: .milliseconds(200))
        }
        refreshBluetooth()
    }

    private func refreshAudio() {
        // Each assignment notifies observers, so skip the ones that change nothing.
        let latest = audio.devices()
        if latest != devices { devices = latest }
        let output = audio.defaultDevice(.output)
        if output != currentOutput { currentOutput = output }
        let input = audio.defaultDevice(.input)
        if input != currentInput { currentInput = input }
        // The device came back by itself, so an old complaint about it is wrong now.
        if errorMessage != nil, isActive { errorMessage = nil }
    }

    private func refreshBluetooth() {
        let access = bluetooth.access
        if access != bluetoothAccess {
            bluetoothAccess = access
            errorMessage = nil
        }
        paired = bluetooth.pairedAudioDevices()
    }

    private func choice(_ direction: AudioDirection) -> SavedDevice? {
        switch direction {
        case .output: outputChoice
        case .input: inputChoice
        }
    }

    private func current(_ direction: AudioDirection) -> AudioObjectID? {
        switch direction {
        case .output: currentOutput
        case .input: currentInput
        }
    }

    // MARK: - Persistence

    private func save(_ choice: SavedDevice?, _ direction: AudioDirection) {
        defaults.set(choice.flatMap { try? JSONEncoder().encode($0) }, forKey: direction.rawValue)
    }

    private static func load(_ direction: AudioDirection, from defaults: UserDefaults) -> SavedDevice? {
        defaults.data(forKey: direction.rawValue).flatMap { try? JSONDecoder().decode(SavedDevice.self, from: $0) }
    }
}
