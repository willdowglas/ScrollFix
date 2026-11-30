@testable import ScrollFixCore

@MainActor
final class FakeScrollEventTap: ScrollEventTapping {
    var canStart = true
    private(set) var isRunning = false
    private(set) var startCount = 0
    private(set) var stopCount = 0

    func start() -> Bool {
        startCount += 1
        if canStart { isRunning = true }
        return isRunning
    }

    func stop() {
        stopCount += 1
        isRunning = false
    }
}
