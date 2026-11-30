import AppKit
import ScrollFixCore
import SwiftUI

@main
struct ScrollFixApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        MenuBarExtra {
            MenuContent(model: appDelegate.model)
        } label: {
            Image(systemName: appDelegate.model.isMouseInversionActive ? "computermouse.fill" : "computermouse")
                .accessibilityLabel("ScrollFix")
        }
        .menuBarExtraStyle(.menu)
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    let model = AppModel()
    private var observers: [any NSObjectProtocol] = []

    func applicationDidFinishLaunching(_ notification: Notification) {
        model.start()

        // Re-read the system state whenever the menu opens, and when natural
        // scrolling is changed elsewhere (e.g. in System Settings).
        let model = model
        observers.append(
            NotificationCenter.default.addObserver(
                forName: NSMenu.didBeginTrackingNotification,
                object: nil,
                queue: .main
            ) { _ in
                MainActor.assumeIsolated { model.refresh() }
            }
        )
        observers.append(
            DistributedNotificationCenter.default().addObserver(
                forName: SystemNaturalScrolling.didChangeNotification,
                object: nil,
                queue: .main
            ) { _ in
                MainActor.assumeIsolated { model.refresh() }
            }
        )
    }
}
