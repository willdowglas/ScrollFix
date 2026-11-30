import CoreGraphics

/// Something that can intercept scroll events system-wide.
@MainActor
public protocol ScrollEventTapping: AnyObject {
    var isRunning: Bool { get }

    /// Starts intercepting scroll events.
    /// - Returns: `false` when the tap could not be created, usually because
    ///   the app has not been granted Accessibility permission.
    @discardableResult
    func start() -> Bool

    /// Stops intercepting scroll events. Safe to call when not running.
    func stop()
}

/// A session-wide `CGEvent` tap that runs every scroll event through `ScrollInverter`.
@MainActor
public final class ScrollEventTap: ScrollEventTapping {
    private var machPort: CFMachPort?
    private var runLoopSource: CFRunLoopSource?

    public init() {}

    public var isRunning: Bool { machPort != nil }

    @discardableResult
    public func start() -> Bool {
        if isRunning { return true }

        // The tap keeps a strong reference to `self` while it is installed;
        // it is balanced in `stop()`.
        let context = Unmanaged.passRetained(self)
        guard
            let port = CGEvent.tapCreate(
                tap: .cgSessionEventTap,
                place: .headInsertEventTap,
                options: .defaultTap,
                eventsOfInterest: CGEventMask(1 << CGEventType.scrollWheel.rawValue),
                callback: scrollEventTapCallback,
                userInfo: context.toOpaque()
            )
        else {
            context.release()
            return false
        }

        let source = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, port, 0)
        CFRunLoopAddSource(CFRunLoopGetMain(), source, .commonModes)
        CGEvent.tapEnable(tap: port, enable: true)
        machPort = port
        runLoopSource = source
        return true
    }

    public func stop() {
        guard let port = machPort else { return }
        CGEvent.tapEnable(tap: port, enable: false)
        if let runLoopSource {
            CFRunLoopRemoveSource(CFRunLoopGetMain(), runLoopSource, .commonModes)
        }
        CFMachPortInvalidate(port)
        machPort = nil
        runLoopSource = nil
        Unmanaged.passUnretained(self).release()
    }

    /// The system disables taps that are too slow or when secure input kicks in.
    fileprivate func reenable() {
        guard let machPort else { return }
        CGEvent.tapEnable(tap: machPort, enable: true)
    }
}

private func scrollEventTapCallback(
    proxy: CGEventTapProxy,
    type: CGEventType,
    event: CGEvent,
    userInfo: UnsafeMutableRawPointer?
) -> Unmanaged<CGEvent>? {
    switch type {
    case .tapDisabledByTimeout, .tapDisabledByUserInput:
        if let userInfo {
            let tap = Unmanaged<ScrollEventTap>.fromOpaque(userInfo).takeUnretainedValue()
            // The run loop source is installed on the main run loop.
            MainActor.assumeIsolated { tap.reenable() }
        }
    case .scrollWheel:
        ScrollInverter.invertIfNeeded(event)
    default:
        break
    }
    return Unmanaged.passUnretained(event)
}
