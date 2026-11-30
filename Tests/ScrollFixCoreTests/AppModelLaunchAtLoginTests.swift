import Foundation
import Testing

@testable import ScrollFixCore

@MainActor
@Suite("AppModel – launch at login")
struct AppModelLaunchAtLoginTests {
    let launchAtLogin = FakeLaunchAtLogin()

    private func makeModel() -> AppModel {
        let model = AppModel(
            scrollTap: FakeScrollEventTap(),
            accessibility: FakeAccessibilityPermission(isGranted: true),
            naturalScrolling: FakeNaturalScrolling(isEnabled: true),
            launchAtLogin: launchAtLogin,
            defaults: .ephemeral()
        )
        model.start()
        return model
    }

    @Test("The registration status is read on start")
    func readsStatus() {
        launchAtLogin.status = .enabled
        let model = makeModel()

        #expect(model.launchAtLoginStatus == .enabled)
        #expect(model.isLaunchAtLoginEnabled)
    }

    @Test("Enabling and disabling registers and unregisters the app")
    func togglesRegistration() {
        let model = makeModel()

        model.setLaunchAtLoginEnabled(true)
        #expect(model.isLaunchAtLoginEnabled)

        model.setLaunchAtLoginEnabled(false)
        #expect(!model.isLaunchAtLoginEnabled)
        #expect(launchAtLogin.setCalls == [true, false])
    }

    @Test("A registration awaiting approval still shows as enabled")
    func requiresApprovalCountsAsEnabled() {
        launchAtLogin.statusAfterRegistering = .requiresApproval
        let model = makeModel()

        model.setLaunchAtLoginEnabled(true)

        #expect(model.launchAtLoginStatus == .requiresApproval)
        #expect(model.isLaunchAtLoginEnabled)
    }

    @Test("Failures are reported and the toggle reflects the real status")
    func reportsFailures() {
        launchAtLogin.shouldFail = true
        let model = makeModel()

        model.setLaunchAtLoginEnabled(true)

        #expect(model.errorMessage != nil)
        #expect(!model.isLaunchAtLoginEnabled)
    }

    @Test("A successful change clears a previous error")
    func clearsError() {
        launchAtLogin.shouldFail = true
        let model = makeModel()
        model.setLaunchAtLoginEnabled(true)

        launchAtLogin.shouldFail = false
        model.setLaunchAtLoginEnabled(true)

        #expect(model.errorMessage == nil)
        #expect(model.isLaunchAtLoginEnabled)
    }

    @Test("Opening Login Items is forwarded to the system")
    func opensLoginItems() {
        let model = makeModel()
        model.openLoginItemsSettings()

        #expect(launchAtLogin.openSettingsCount == 1)
    }
}
