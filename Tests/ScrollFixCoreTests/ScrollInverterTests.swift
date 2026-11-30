import CoreGraphics
import Testing

@testable import ScrollFixCore

@Suite("ScrollInverter")
struct ScrollInverterTests {
    private func makeScrollEvent(vertical: Int32, horizontal: Int32, continuous: Bool) throws -> CGEvent {
        let event = try #require(
            CGEvent(
                scrollWheelEvent2Source: nil,
                units: .line,
                wheelCount: 2,
                wheel1: vertical,
                wheel2: horizontal,
                wheel3: 0
            ))
        event.setIntegerValueField(.scrollWheelEventIsContinuous, value: continuous ? 1 : 0)
        return event
    }

    private func snapshot(_ event: CGEvent) -> (integers: [Int64], fixedPoints: [Double]) {
        (
            ScrollInverter.integerFields.map { event.getIntegerValueField($0) },
            ScrollInverter.fixedPointFields.map { event.getDoubleValueField($0) }
        )
    }

    @Test("Discrete wheel events are inverted on both axes")
    func invertsDiscreteEvents() throws {
        let event = try makeScrollEvent(vertical: 3, horizontal: -2, continuous: false)
        let before = snapshot(event)

        #expect(ScrollInverter.invertIfNeeded(event))

        let after = snapshot(event)
        #expect(after.integers == before.integers.map { -$0 })
        #expect(after.fixedPoints == before.fixedPoints.map { -$0 })
        #expect(event.getIntegerValueField(.scrollWheelEventDeltaAxis1) == -3)
        #expect(event.getIntegerValueField(.scrollWheelEventDeltaAxis2) == 2)
    }

    @Test("Continuous (trackpad) events are left untouched")
    func ignoresContinuousEvents() throws {
        let event = try makeScrollEvent(vertical: 3, horizontal: -2, continuous: true)
        let before = snapshot(event)

        #expect(!ScrollInverter.invertIfNeeded(event))

        let after = snapshot(event)
        #expect(after.integers == before.integers)
        #expect(after.fixedPoints == before.fixedPoints)
    }

    @Test("Inverting twice restores the original deltas")
    func doubleInversionIsIdentity() throws {
        let event = try makeScrollEvent(vertical: -5, horizontal: 1, continuous: false)
        let before = snapshot(event)

        ScrollInverter.invert(event)
        ScrollInverter.invert(event)

        let after = snapshot(event)
        #expect(after.integers == before.integers)
        #expect(after.fixedPoints == before.fixedPoints)
    }

    @Test("Non-scroll events are never inverted")
    func ignoresOtherEventTypes() throws {
        let event = try #require(CGEvent(keyboardEventSource: nil, virtualKey: 0, keyDown: true))
        #expect(!ScrollInverter.shouldInvert(event))
        #expect(!ScrollInverter.invertIfNeeded(event))
    }
}
