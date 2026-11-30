@testable import ScrollFixCore

final class FakeNaturalScrolling: NaturalScrollingControlling {
    var isEnabled: Bool
    private(set) var setCalls: [Bool] = []

    init(isEnabled: Bool) {
        self.isEnabled = isEnabled
    }

    func setEnabled(_ enabled: Bool) {
        setCalls.append(enabled)
        isEnabled = enabled
    }
}
