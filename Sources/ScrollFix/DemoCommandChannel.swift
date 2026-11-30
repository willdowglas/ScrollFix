import AppKit

/// Lets a script drive the menu to record the README screenshots and GIF,
/// without giving the recording tool Accessibility access.
///
/// It is only active when ScrollFix is launched with `--demo-commands <file>`.
/// ScrollFix then checks that file ten times a second, runs the commands in
/// it (one per line) and deletes it. Commands:
///
///     open                         open the menu
///     close                        close the menu
///     toggle natural|invert|login  flip a switch, as if it were clicked
///
/// Write the file atomically (write a temporary file, then `mv` it into place)
/// so a command is never read half-written.
@MainActor
final class DemoCommandChannel {
    private let url: URL
    private let menuController: StatusMenuController
    private var timer: Timer?

    /// The channel requested on the command line, if any.
    static func fromLaunchArguments(
        _ arguments: [String] = CommandLine.arguments, menuController: StatusMenuController
    ) -> DemoCommandChannel? {
        guard let flag = arguments.firstIndex(of: "--demo-commands"), arguments.indices.contains(flag + 1) else {
            return nil
        }
        return DemoCommandChannel(url: URL(fileURLWithPath: arguments[flag + 1]), menuController: menuController)
    }

    private init(url: URL, menuController: StatusMenuController) {
        self.url = url
        self.menuController = menuController
    }

    func start() {
        // `.common` includes the event tracking mode, so commands keep running
        // while the menu is open.
        let timer = Timer(timeInterval: 0.1, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.poll() }
        }
        RunLoop.main.add(timer, forMode: .common)
        self.timer = timer
    }

    private func poll() {
        guard let text = try? String(contentsOf: url, encoding: .utf8) else { return }
        try? FileManager.default.removeItem(at: url)
        for line in text.split(whereSeparator: \.isNewline) {
            menuController.performDemoCommand(line.trimmingCharacters(in: .whitespaces))
        }
    }
}
