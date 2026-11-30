@testable import ScrollFixCore

struct FakeLaunchAtLoginError: Error {}

@MainActor
final class FakeLaunchAtLogin: LaunchAtLoginControlling {
    var status: LaunchAtLoginStatus
    /// The status reported after a successful registration.
    var statusAfterRegistering = LaunchAtLoginStatus.enabled
    var shouldFail = false
    private(set) var setCalls: [Bool] = []
    private(set) var openSettingsCount = 0

    init(status: LaunchAtLoginStatus = .disabled) {
        self.status = status
    }

    func setEnabled(_ enabled: Bool) throws {
        setCalls.append(enabled)
        if shouldFail { throw FakeLaunchAtLoginError() }
        status = enabled ? statusAfterRegistering : .disabled
    }

    func openSystemSettings() { openSettingsCount += 1 }
}
