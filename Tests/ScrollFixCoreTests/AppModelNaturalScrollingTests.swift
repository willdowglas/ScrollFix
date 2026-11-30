import Foundation
import Testing

@testable import ScrollFixCore

@MainActor
@Suite("AppModel – natural scrolling")
struct AppModelNaturalScrollingTests {
    private func makeModel(naturalScrolling: FakeNaturalScrolling) -> AppModel {
        AppModel(
            scrollTap: FakeScrollEventTap(),
            accessibility: FakeAccessibilityPermission(isGranted: true),
            naturalScrolling: naturalScrolling,
            launchAtLogin: FakeLaunchAtLogin(),
            defaults: .ephemeral()
        )
    }

    @Test("The current system setting is read on start", arguments: [true, false])
    func readsSystemSetting(enabled: Bool) {
        let model = makeModel(naturalScrolling: FakeNaturalScrolling(isEnabled: enabled))
        model.start()

        #expect(model.isNaturalScrollingEnabled == enabled)
    }

    @Test("Toggling writes the system setting")
    func writesSystemSetting() {
        let naturalScrolling = FakeNaturalScrolling(isEnabled: true)
        let model = makeModel(naturalScrolling: naturalScrolling)
        model.start()

        model.setNaturalScrollingEnabled(false)

        #expect(naturalScrolling.setCalls == [false])
        #expect(!model.isNaturalScrollingEnabled)
    }

    @Test("Changes made outside the app are picked up on refresh")
    func picksUpExternalChanges() {
        let naturalScrolling = FakeNaturalScrolling(isEnabled: true)
        let model = makeModel(naturalScrolling: naturalScrolling)
        model.start()

        naturalScrolling.isEnabled = false
        model.refresh()

        #expect(!model.isNaturalScrollingEnabled)
    }

    @Test("The model reflects what the system reports after a write")
    func reflectsSystemAfterWrite() {
        final class StubbornNaturalScrolling: NaturalScrollingControlling {
            var isEnabled: Bool { true }
            func setEnabled(_ enabled: Bool) {}
        }
        let model = AppModel(
            scrollTap: FakeScrollEventTap(),
            accessibility: FakeAccessibilityPermission(isGranted: true),
            naturalScrolling: StubbornNaturalScrolling(),
            launchAtLogin: FakeLaunchAtLogin(),
            defaults: .ephemeral()
        )

        model.setNaturalScrollingEnabled(false)

        #expect(model.isNaturalScrollingEnabled)
    }
}
