import Foundation

/// Turns a value in the app's own range into a level from 0 to 1 and back. Pure arithmetic, so it's easy to test.
struct Scale {
    var lower: Double
    var upper: Double
    /// In the app's own units. Nil slides freely.
    var step: Double?

    private var span: Double { upper - lower }

    func level(of value: Double) -> Double {
        guard span > 0, value.isFinite else { return 0 }
        return min(1, max(0, (value - lower) / span))
    }

    func value(at level: Double) -> Double {
        let free = lower + min(1, max(0, level)) * span
        guard let step, step > 0 else { return free }
        return min(upper, lower + ((free - lower) / step).rounded() * step)
    }

    /// The level a finger has reached: where it started plus how far it went. It never jumps to the finger.
    func level(from start: Double, moved distance: Double, along length: Double) -> Double {
        guard length > 0 else { return start }
        return min(1, max(0, start + distance / length))
    }

    /// Which notch a level is in, for the ticks under the finger: one per step, or twenty along a free slider.
    func notch(at level: Double) -> Int {
        guard let step, step > 0, span > 0 else { return Int((level * 20).rounded()) }
        return Int((level * span / step).rounded())
    }

    /// How far one press of an arrow key goes, as a level.
    var nudge: Double {
        guard let step, step > 0, span > 0 else { return 0.05 }
        return step / span
    }
}
