import Foundation
import Observation

/// The app's state and the single place where user intents are applied.
@MainActor
@Observable
public final class AppModel {
    enum DefaultsKey {
        static let mouseInversionEnabled = "mouseInversionEnabled"
    }

    /// Whether the user wants mouse wheel scrolling inverted (persisted).
    public private(set) var isMouseInversionEnabled: Bool

    /// Whether the event tap is actually installed and inverting events.
    public private(set) var isMouseInversionActive = false

    public private(set) var isAccessibilityGranted = false

    /// Mirrors the system-wide "Natural scrolling" setting.
    public private(set) var isNaturalScrollingEnabled = true

    public private(set) var launchAtLoginStatus = LaunchAtLoginStatus.disabled

    /// The toggle is on once the app is registered, even while awaiting approval.
    public var isLaunchAtLoginEnabled: Bool { launchAtLoginStatus != .disabled }

    public var inversionStatus: InversionStatus {
        if !isMouseInversionEnabled { return .off }
        if !isAccessibilityGranted { return .needsAccessibility }
        return isMouseInversionActive ? .active : .unavailable
    }

    /// The last error raised while changing a setting, shown to the user.
    public private(set) var errorMessage: String?

    @ObservationIgnored private let scrollTap: any ScrollEventTapping
    @ObservationIgnored private let accessibility: any AccessibilityPermissionProviding
    @ObservationIgnored private let naturalScrolling: any NaturalScrollingControlling
    @ObservationIgnored private let launchAtLogin: any LaunchAtLoginControlling
    @ObservationIgnored private let defaults: UserDefaults
    @ObservationIgnored private let permissionPollingInterval: Duration
    @ObservationIgnored private var permissionPolling: Task<Void, Never>?

    public init(
        scrollTap: any ScrollEventTapping = ScrollEventTap(),
        accessibility: any AccessibilityPermissionProviding = AccessibilityPermission(),
        naturalScrolling: any NaturalScrollingControlling = SystemNaturalScrolling(),
        launchAtLogin: any LaunchAtLoginControlling = SystemLaunchAtLogin(),
        defaults: UserDefaults = .standard,
        permissionPollingInterval: Duration = .seconds(1)
    ) {
        self.scrollTap = scrollTap
        self.accessibility = accessibility
        self.naturalScrolling = naturalScrolling
        self.launchAtLogin = launchAtLogin
        self.defaults = defaults
        self.permissionPollingInterval = permissionPollingInterval
        defaults.register(defaults: [DefaultsKey.mouseInversionEnabled: true])
        isMouseInversionEnabled = defaults.bool(forKey: DefaultsKey.mouseInversionEnabled)
    }

    /// Reads the current state of the system and applies the user's preferences.
    public func start() {
        refresh()
    }

    /// Re-reads the system state, e.g. when the menu is opened. Whenever the
    /// Accessibility permission is missing (never granted or revoked later), polls
    /// for it so inversion resumes as soon as it is granted.
    public func refresh() {
        isAccessibilityGranted = accessibility.isGranted
        if !isAccessibilityGranted {
            startPermissionPolling()
        }
        isNaturalScrollingEnabled = naturalScrolling.isEnabled
        launchAtLoginStatus = launchAtLogin.status
        applyMouseInversion()
    }

    public func setNaturalScrollingEnabled(_ enabled: Bool) {
        naturalScrolling.setEnabled(enabled)
        isNaturalScrollingEnabled = naturalScrolling.isEnabled
    }

    public func setMouseInversionEnabled(_ enabled: Bool) {
        isMouseInversionEnabled = enabled
        defaults.set(enabled, forKey: DefaultsKey.mouseInversionEnabled)
        applyMouseInversion()
    }

    public func setLaunchAtLoginEnabled(_ enabled: Bool) {
        do {
            try launchAtLogin.setEnabled(enabled)
            errorMessage = nil
        } catch {
            errorMessage = "Couldn't change launch at login: \(error.localizedDescription)"
        }
        launchAtLoginStatus = launchAtLogin.status
    }

    public func openLoginItemsSettings() {
        launchAtLogin.openSystemSettings()
    }

    public func requestAccessibilityAccess() {
        accessibility.requestAccess()
        startPermissionPolling()
    }

    public func openAccessibilitySettings() {
        accessibility.openSystemSettings()
        startPermissionPolling()
    }

    private func applyMouseInversion() {
        if isMouseInversionEnabled && isAccessibilityGranted {
            scrollTap.start()
        } else {
            scrollTap.stop()
        }
        isMouseInversionActive = scrollTap.isRunning
    }

    private func startPermissionPolling() {
        guard permissionPolling == nil else { return }
        permissionPolling = Task { [weak self] in
            while !Task.isCancelled {
                try? await Task.sleep(for: self?.permissionPollingInterval ?? .seconds(1))
                guard let self else { return }
                if self.accessibility.isGranted {
                    self.refresh()
                    self.permissionPolling = nil
                    return
                }
            }
        }
    }
}
