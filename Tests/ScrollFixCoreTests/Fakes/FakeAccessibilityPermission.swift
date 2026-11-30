@testable import ScrollFixCore

@MainActor
final class FakeAccessibilityPermission: AccessibilityPermissionProviding {
    var isGranted: Bool
    private(set) var requestCount = 0
    private(set) var openSettingsCount = 0

    init(isGranted: Bool) {
        self.isGranted = isGranted
    }

    func requestAccess() { requestCount += 1 }
    func openSystemSettings() { openSettingsCount += 1 }
}
