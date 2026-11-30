import Foundation

extension UserDefaults {
    /// A throwaway defaults domain so tests never touch the real app preferences.
    static func ephemeral() -> UserDefaults {
        let suiteName = "ScrollFixTests.\(UUID().uuidString)"
        let defaults = UserDefaults(suiteName: suiteName)!
        defaults.removePersistentDomain(forName: suiteName)
        return defaults
    }
}
