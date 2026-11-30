import AppKit
import ScrollFixCore

/// A menu bar agent (`LSUIElement`), so there is no Dock icon or main window,
/// only the status item managed by `StatusMenuController`.
@main
enum ScrollFixApp {
    @MainActor
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        withExtendedLifetime(delegate) { app.run() }
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let model = AppModel()
    private var menuController: StatusMenuController?
    private var demoCommands: DemoCommandChannel?
    private var observers: [any NSObjectProtocol] = []

    func applicationDidFinishLaunching(_ notification: Notification) {
        model.start()
        let menuController = StatusMenuController(model: model)
        self.menuController = menuController
        demoCommands = DemoCommandChannel.fromLaunchArguments(menuController: menuController)
        demoCommands?.start()

        // Natural scrolling can also be changed in System Settings.
        let model = model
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
