import Foundation

/// Reads and changes the system-wide "Natural scrolling" setting.
public protocol NaturalScrollingControlling {
    var isEnabled: Bool { get }
    func setEnabled(_ enabled: Bool)
}

/// Controls the same setting as System Settings › Mouse/Trackpad › Natural scrolling.
///
/// The change is applied live through the private `PreferencePanesSupport`
/// framework used by System Settings. If that symbol is ever unavailable the
/// preference is still written, but it may only take effect after logging out.
public struct SystemNaturalScrolling: NaturalScrollingControlling {
    static let preferenceKey = "com.apple.swipescrolldirection"

    /// Posted (distributed) whenever the setting changes, including from System Settings.
    public static let didChangeNotification = Notification.Name("SwipeScrollDirectionDidChangeNotification")

    public init() {}

    public var isEnabled: Bool {
        if let getter = PreferencePanesSupport.swipeScrollDirection {
            return getter()
        }
        CFPreferencesAppSynchronize(kCFPreferencesAnyApplication)
        let value = CFPreferencesCopyAppValue(Self.preferenceKey as CFString, kCFPreferencesAnyApplication)
        // Natural scrolling is on by default on macOS.
        return (value as? Bool) ?? true
    }

    public func setEnabled(_ enabled: Bool) {
        if let setter = PreferencePanesSupport.setSwipeScrollDirection {
            setter(enabled)
            return
        }
        CFPreferencesSetValue(
            Self.preferenceKey as CFString,
            enabled as CFBoolean,
            kCFPreferencesAnyApplication,
            kCFPreferencesCurrentUser,
            kCFPreferencesAnyHost
        )
        CFPreferencesSynchronize(kCFPreferencesAnyApplication, kCFPreferencesCurrentUser, kCFPreferencesAnyHost)
        DistributedNotificationCenter.default().postNotificationName(
            Self.didChangeNotification,
            object: nil,
            userInfo: nil,
            deliverImmediately: true
        )
    }
}

/// Lazily resolved symbols from the private PreferencePanesSupport framework.
private enum PreferencePanesSupport {
    typealias Getter = @convention(c) () -> Bool
    typealias Setter = @convention(c) (Bool) -> Void

    private static let path =
        "/System/Library/PrivateFrameworks/PreferencePanesSupport.framework/PreferencePanesSupport"

    static var swipeScrollDirection: Getter? {
        symbol("swipeScrollDirection").map { unsafeBitCast($0, to: Getter.self) }
    }

    static var setSwipeScrollDirection: Setter? {
        symbol("setSwipeScrollDirection").map { unsafeBitCast($0, to: Setter.self) }
    }

    /// `dlopen` is reference counted and cached by dyld, so resolving on demand is cheap.
    private static func symbol(_ name: String) -> UnsafeMutableRawPointer? {
        guard let handle = dlopen(path, RTLD_LAZY) else { return nil }
        return dlsym(handle, name)
    }
}
