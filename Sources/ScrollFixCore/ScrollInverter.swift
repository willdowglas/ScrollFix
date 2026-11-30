import CoreGraphics

/// Inverts the direction of discrete scroll events (classic mouse wheels)
/// while leaving continuous ones (trackpads, Magic Mouse) untouched.
public enum ScrollInverter {
    static let integerFields: [CGEventField] = [
        .scrollWheelEventDeltaAxis1,
        .scrollWheelEventDeltaAxis2,
        .scrollWheelEventPointDeltaAxis1,
        .scrollWheelEventPointDeltaAxis2,
    ]

    static let fixedPointFields: [CGEventField] = [
        .scrollWheelEventFixedPtDeltaAxis1,
        .scrollWheelEventFixedPtDeltaAxis2,
    ]

    /// Whether the event comes from a device with continuous scrolling (e.g. a trackpad).
    public static func isContinuous(_ event: CGEvent) -> Bool {
        event.getIntegerValueField(.scrollWheelEventIsContinuous) != 0
    }

    /// Whether the event is a discrete scroll wheel event that should be inverted.
    public static func shouldInvert(_ event: CGEvent) -> Bool {
        event.type == .scrollWheel && !isContinuous(event)
    }

    /// Inverts the event in place when it is a discrete scroll wheel event.
    /// - Returns: `true` when the event was inverted.
    @discardableResult
    public static func invertIfNeeded(_ event: CGEvent) -> Bool {
        guard shouldInvert(event) else { return false }
        invert(event)
        return true
    }

    /// Negates every delta of a scroll event, on both axes.
    public static func invert(_ event: CGEvent) {
        // Read every value before writing: setting one field may recompute the others.
        let integers = integerFields.map { event.getIntegerValueField($0) }
        let fixedPoints = fixedPointFields.map { event.getDoubleValueField($0) }
        for (field, value) in zip(fixedPointFields, fixedPoints) {
            event.setDoubleValueField(field, value: -value)
        }
        for (field, value) in zip(integerFields, integers) {
            event.setIntegerValueField(field, value: -value)
        }
    }
}
