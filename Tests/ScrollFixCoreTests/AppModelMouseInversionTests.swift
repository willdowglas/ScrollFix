import Foundation
import Testing

@testable import ScrollFixCore

@MainActor
@Suite("AppModel – mouse inversion")
struct AppModelMouseInversionTests {
    let tap = FakeScrollEventTap()
    let defaults = UserDefaults.ephemeral()

    private func makeModel(accessibilityGranted: Bool = true) -> (AppModel, FakeAccessibilityPermission) {
        let accessibility = FakeAccessibilityPermission(isGranted: accessibilityGranted)
        let model = AppModel(
            scrollTap: tap,
            accessibility: accessibility,
            naturalScrolling: FakeNaturalScrolling(isEnabled: true),
            launchAtLogin: FakeLaunchAtLogin(),
            defaults: defaults,
            permissionPollingInterval: .milliseconds(10)
        )
        return (model, accessibility)
    }

    @Test("Mouse inversion is enabled by default and starts the tap")
    func enabledByDefault() {
        let (model, _) = makeModel()
        model.start()

        #expect(model.isMouseInversionEnabled)
        #expect(model.isMouseInversionActive)
        #expect(tap.isRunning)
    }

    @Test("Disabling mouse inversion stops the tap and persists the choice")
    func disablingStopsTap() {
        let (model, _) = makeModel()
        model.start()

        model.setMouseInversionEnabled(false)

        #expect(!model.isMouseInversionEnabled)
        #expect(!model.isMouseInversionActive)
        #expect(!tap.isRunning)
        #expect(defaults.bool(forKey: AppModel.DefaultsKey.mouseInversionEnabled) == false)
    }

    @Test("The persisted preference is restored on launch")
    func restoresPreference() {
        defaults.set(false, forKey: AppModel.DefaultsKey.mouseInversionEnabled)
        let (model, _) = makeModel()
        model.start()

        #expect(!model.isMouseInversionEnabled)
        #expect(!tap.isRunning)
    }

    @Test("Without Accessibility permission the tap is not started")
    func requiresAccessibility() {
        let (model, _) = makeModel(accessibilityGranted: false)
        model.start()

        #expect(!model.isAccessibilityGranted)
        #expect(model.isMouseInversionEnabled)
        #expect(!model.isMouseInversionActive)
        #expect(tap.startCount == 0)
    }

    @Test("Granting Accessibility starts the tap on the next refresh")
    func startsAfterPermissionGranted() {
        let (model, accessibility) = makeModel(accessibilityGranted: false)
        model.start()

        accessibility.isGranted = true
        model.refresh()

        #expect(model.isAccessibilityGranted)
        #expect(model.isMouseInversionActive)
    }

    @Test("Inversion starts on its own once Accessibility is granted")
    func pollsForPermission() async throws {
        let (model, accessibility) = makeModel(accessibilityGranted: false)
        model.start()

        accessibility.isGranted = true
        try await waitUntil { model.isMouseInversionActive }

        #expect(model.isAccessibilityGranted)
    }

    @Test("Inversion resumes on its own when a revoked permission is granted again")
    func pollsAfterRevocation() async throws {
        let (model, accessibility) = makeModel()
        model.start()

        accessibility.isGranted = false
        model.refresh()
        #expect(!model.isMouseInversionActive)

        accessibility.isGranted = true
        try await waitUntil { model.isMouseInversionActive }
    }

    private func waitUntil(_ condition: () -> Bool) async throws {
        for _ in 0..<200 where !condition() {
            try await Task.sleep(for: .milliseconds(10))
        }
        #expect(condition())
    }

    @Test("The status summarises inversion, permission and tap state")
    func reportsStatus() {
        let (model, accessibility) = makeModel(accessibilityGranted: false)
        model.start()
        #expect(model.inversionStatus == .needsAccessibility)

        accessibility.isGranted = true
        model.refresh()
        #expect(model.inversionStatus == .active)

        model.setMouseInversionEnabled(false)
        #expect(model.inversionStatus == .off)

        tap.canStart = false
        model.setMouseInversionEnabled(true)
        #expect(model.inversionStatus == .unavailable)
    }

    @Test("A tap that fails to start is reported as inactive")
    func reportsFailedTap() {
        tap.canStart = false
        let (model, _) = makeModel()
        model.start()

        #expect(model.isMouseInversionEnabled)
        #expect(!model.isMouseInversionActive)
    }

    @Test("Permission actions are forwarded to the provider")
    func forwardsPermissionActions() {
        let (model, accessibility) = makeModel(accessibilityGranted: false)

        model.requestAccessibilityAccess()
        model.openAccessibilitySettings()

        #expect(accessibility.requestCount == 1)
        #expect(accessibility.openSettingsCount == 1)
    }
}
