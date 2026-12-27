import Testing
@testable import SelkieSliders

struct ScaleTests {
    private let free = Scale(lower: 0, upper: 1)
    private let percent = Scale(lower: 0, upper: 100, step: 5)

    @Test func valuesOutsideTheRangeStayInside() {
        #expect(free.level(of: -3) == 0)
        #expect(free.level(of: 9) == 1)
        #expect(free.level(of: .nan) == 0)
        #expect(free.value(at: 1.4) == 1)
        #expect(free.value(at: -0.2) == 0)
    }

    @Test func rangesThatDontStartAtZero() {
        let warmth = Scale(lower: 2700, upper: 6500)
        #expect(warmth.level(of: 2700) == 0)
        #expect(warmth.level(of: 4600) == 0.5)
        #expect(warmth.value(at: 0.5) == 4600)
        #expect(Scale(lower: -10, upper: 10).value(at: 0.25) == -5)
    }

    @Test func anEmptyRangeDoesNoHarm() {
        let nothing = Scale(lower: 4, upper: 4, step: 1)
        #expect(nothing.level(of: 4) == 0)
        #expect(nothing.value(at: 0.7) == 4)
        #expect(nothing.nudge == 0.05)
    }

    @Test func stepsSnap() {
        #expect(percent.value(at: 0.52) == 50)
        #expect(percent.value(at: 0.53) == 55)
        #expect(percent.value(at: 1) == 100)
        // The last stop may sit past the end of the range; it never goes over.
        #expect(Scale(lower: 0, upper: 10, step: 4).value(at: 1) <= 10)
    }

    @Test func aFingerMovesTheLevelFromWhereItWas() {
        #expect(free.level(from: 0.4, moved: 0, along: 200) == 0.4)
        #expect(free.level(from: 0.4, moved: 50, along: 200) == 0.65)
        #expect(free.level(from: 0.4, moved: -500, along: 200) == 0)
        #expect(free.level(from: 0.4, moved: 500, along: 200) == 1)
        #expect(free.level(from: 0.4, moved: 50, along: 0) == 0.4)
    }

    @Test func oneTickPerNotch() {
        #expect(percent.notch(at: 0) == 0)
        #expect(percent.notch(at: 1) == 20)
        #expect(free.notch(at: 0.51) == free.notch(at: 0.49))
        #expect(free.notch(at: 0.5) != free.notch(at: 0.6))
        #expect(percent.nudge == 0.05)
    }
}
