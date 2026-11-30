/// A one-line summary of what mouse inversion is doing right now.
public enum InversionStatus: Equatable, Sendable {
    /// The event tap is installed and inverting mouse wheels.
    case active
    /// The user turned mouse inversion off.
    case off
    /// Inversion is on but waits for the Accessibility permission.
    case needsAccessibility
    /// Inversion is on and permitted, but the event tap could not be created.
    case unavailable

    public var title: String {
        switch self {
        case .active: "Mouse inversion is active"
        case .off: "Mouse inversion is off"
        case .needsAccessibility: "Accessibility access needed"
        case .unavailable: "Mouse inversion couldn't start"
        }
    }
}
