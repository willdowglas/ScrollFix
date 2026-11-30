import AppKit
import ApplicationServices

/// Reads and requests the Accessibility permission required by the event tap.
@MainActor
public protocol AccessibilityPermissionProviding {
    var isGranted: Bool { get }

    /// Shows the system prompt asking the user to grant Accessibility access.
    func requestAccess()

    /// Opens System Settings at Privacy & Security › Accessibility.
    func openSystemSettings()
}

public struct AccessibilityPermission: AccessibilityPermissionProviding {
    static let settingsURL = URL(
        string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility"
    )!

    public init() {}

    public var isGranted: Bool { AXIsProcessTrusted() }

    public func requestAccess() {
        let options = ["AXTrustedCheckOptionPrompt": true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
    }

    public func openSystemSettings() {
        NSWorkspace.shared.open(Self.settingsURL)
    }
}
