/// A device the user picked. The name is kept so it can be shown while the device is away.
struct SavedDevice: Codable, Hashable, Identifiable, Sendable {
    let key: String
    let name: String

    var id: String { key }

    // Renaming a device must not lose the selection, so only the key counts.
    static func == (lhs: Self, rhs: Self) -> Bool { lhs.key == rhs.key }
    func hash(into hasher: inout Hasher) { hasher.combine(key) }
}
