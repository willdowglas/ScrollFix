import Foundation
import Testing

@testable import ScrollFixCore

@Suite("SystemNaturalScrolling")
struct SystemNaturalScrollingTests {
    /// Read-only: tests must never change the user's real system setting.
    @Test("Reading the system setting matches the global preference")
    func readMatchesPreference() {
        let preference =
            CFPreferencesCopyAppValue(
                SystemNaturalScrolling.preferenceKey as CFString,
                kCFPreferencesAnyApplication
            ) as? Bool
        #expect(SystemNaturalScrolling().isEnabled == (preference ?? true))
    }
}
