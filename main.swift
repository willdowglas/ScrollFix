// ScrollFix: inverts scrolling only for mice (discrete wheel events),
// leaving the trackpad (continuous events) untouched.
import Cocoa
import ApplicationServices

let opts = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
if !AXIsProcessTrustedWithOptions(opts) {
    while !AXIsProcessTrusted() { Thread.sleep(forTimeInterval: 2) }
}

var tap: CFMachPort?

let intFields: [CGEventField] = [.scrollWheelEventDeltaAxis1, .scrollWheelEventDeltaAxis2,
                                 .scrollWheelEventPointDeltaAxis1, .scrollWheelEventPointDeltaAxis2]
let fixedFields: [CGEventField] = [.scrollWheelEventFixedPtDeltaAxis1, .scrollWheelEventFixedPtDeltaAxis2]

let callback: CGEventTapCallBack = { _, type, event, _ in
    if type == .tapDisabledByTimeout || type == .tapDisabledByUserInput {
        if let t = tap { CGEvent.tapEnable(tap: t, enable: true) }
        return Unmanaged.passUnretained(event)
    }
    guard type == .scrollWheel else { return Unmanaged.passUnretained(event) }
    let continuous = event.getIntegerValueField(.scrollWheelEventIsContinuous) != 0
    if !continuous {
        // Read everything before writing: setting one field may recompute the others.
        let ints = intFields.map { event.getIntegerValueField($0) }
        let fixeds = fixedFields.map { event.getDoubleValueField($0) }
        for (f, v) in zip(fixedFields, fixeds) { event.setDoubleValueField(f, value: -v) }
        for (f, v) in zip(intFields, ints) { event.setIntegerValueField(f, value: -v) }
    }
    return Unmanaged.passUnretained(event)
}

guard let t = CGEvent.tapCreate(tap: .cgSessionEventTap, place: .headInsertEventTap,
                                options: .defaultTap,
                                eventsOfInterest: CGEventMask(1 << CGEventType.scrollWheel.rawValue),
                                callback: callback, userInfo: nil) else {
    exit(1)
}
tap = t
let src = CFMachPortCreateRunLoopSource(kCFAllocatorDefault, t, 0)
CFRunLoopAddSource(CFRunLoopGetCurrent(), src, .commonModes)
CGEvent.tapEnable(tap: t, enable: true)
CFRunLoopRun()
