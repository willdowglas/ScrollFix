import AppKit
import Foundation

/// Quits the app and opens it again.
///
/// A small shell process is started first. It waits for this process to exit
/// and then reopens the app, so the new copy starts only after the old one has
/// released its event tap and menu bar item.
public enum AppRelauncher {
    /// The command run by the helper process.
    struct Command: Equatable {
        var executable: String
        var arguments: [String]
    }

    /// The helper command for an app at `bundleURL` (or a bare executable when
    /// running outside a bundle, e.g. from `swift run`) whose process is `pid`.
    ///
    /// Paths are passed as positional parameters, never spliced into the
    /// script, so spaces and quotes in them are harmless.
    static func command(bundleURL: URL, executableURL: URL?, pid: Int32) -> Command {
        let waitForExit = "while kill -0 \"$1\" 2>/dev/null; do sleep 0.1; done"
        if bundleURL.pathExtension == "app" {
            return Command(
                executable: "/bin/sh",
                arguments: ["-c", "\(waitForExit); exec /usr/bin/open \"$2\"", "sh", String(pid), bundleURL.path]
            )
        }
        return Command(
            executable: "/bin/sh",
            arguments: [
                "-c", "\(waitForExit); exec \"$2\"", "sh", String(pid), (executableURL ?? bundleURL).path,
            ]
        )
    }

    /// Starts the helper and quits the app. If the helper can't be started the
    /// app keeps running and the error is thrown.
    @MainActor
    public static func relaunch(bundle: Bundle = .main) throws {
        let command = command(
            bundleURL: bundle.bundleURL,
            executableURL: bundle.executableURL,
            pid: ProcessInfo.processInfo.processIdentifier
        )
        let helper = Process()
        helper.executableURL = URL(fileURLWithPath: command.executable)
        helper.arguments = command.arguments
        try helper.run()
        NSApplication.shared.terminate(nil)
    }
}
