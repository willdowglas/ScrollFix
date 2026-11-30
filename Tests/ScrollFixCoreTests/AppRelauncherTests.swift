import Foundation
import Testing

@testable import ScrollFixCore

@Suite("AppRelauncher")
struct AppRelauncherTests {
    @Test("An app bundle is reopened with open(1) once the old process exits")
    func reopensBundle() {
        let command = AppRelauncher.command(
            bundleURL: URL(fileURLWithPath: "/Users/me/Applications/ScrollFix.app"),
            executableURL: URL(fileURLWithPath: "/Users/me/Applications/ScrollFix.app/Contents/MacOS/ScrollFix"),
            pid: 4242
        )

        #expect(command.executable == "/bin/sh")
        #expect(command.arguments.count == 5)
        #expect(command.arguments[0] == "-c")
        #expect(command.arguments[1].hasPrefix("while kill -0 \"$1\""))
        #expect(command.arguments[1].hasSuffix("exec /usr/bin/open \"$2\""))
        #expect(Array(command.arguments[2...]) == ["sh", "4242", "/Users/me/Applications/ScrollFix.app"])
    }

    @Test("Outside a bundle the executable itself is started again")
    func restartsBareExecutable() {
        let command = AppRelauncher.command(
            bundleURL: URL(fileURLWithPath: "/tmp/build/debug"),
            executableURL: URL(fileURLWithPath: "/tmp/build/debug/ScrollFix"),
            pid: 7
        )

        #expect(command.arguments[1].hasSuffix("exec \"$2\""))
        #expect(Array(command.arguments[2...]) == ["sh", "7", "/tmp/build/debug/ScrollFix"])
    }

    @Test("Paths with spaces and quotes stay out of the script")
    func pathsArePositional() {
        let path = "/Volumes/My \"Disk\"/Scroll Fix.app"
        let command = AppRelauncher.command(
            bundleURL: URL(fileURLWithPath: path), executableURL: nil, pid: 1)

        #expect(!command.arguments[1].contains("Disk"))
        #expect(command.arguments.last == path)
    }
}
