import SwiftUI

/// Water at a level from 0 to 1, with two slow waves and a line of foam.
///
/// It fills whatever frame you give it: from the bottom when vertical, from the leading side when horizontal.
/// Clip it to the shape you like.
public struct TideFill: View, Animatable {
    private var level: Double
    private var stir: Double
    private let axis: Axis

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @Environment(\.layoutDirection) private var direction
    @Environment(\.slidersFrozenTime) private var frozenTime

    /// - Parameters:
    ///   - level: How high the water stands, 0 to 1.
    ///   - stir: How rough it is, 0 for calm to 1 for a finger moving through it.
    ///   - axis: Which way it rises.
    public init(level: Double, stir: Double = 0, axis: Axis = .vertical) {
        self.level = level
        self.stir = stir
        self.axis = axis
    }

    nonisolated public var animatableData: AnimatablePair<Double, Double> {
        get { .init(level, stir) }
        set { level = newValue.first; stir = newValue.second }
    }

    public var body: some View {
        let isStill = reduceMotion || frozenTime != nil || level <= 0.001 || level >= 0.999
        // Calm water doesn't need every frame.
        TimelineView(.animation(minimumInterval: stir > 0.05 ? 1 / 60 : 1 / 30, paused: isStill)) { timeline in
            let time = frozenTime ?? (reduceMotion ? 0 : timeline.date.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy: 1000))
            Canvas { context, size in draw(context, size, time) }
        }
        .scaleEffect(x: axis == .horizontal && direction == .rightToLeft ? -1 : 1)
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }

    private func draw(_ context: GraphicsContext, _ size: CGSize, _ time: Double) {
        let level = min(1, max(0, level))
        guard level > 0.001 else { return }
        let across = axis == .vertical ? size.width : size.height
        // Flat when empty or full, so 0 is really empty and 1 really full.
        let calm = min(1, level * 9) * min(1, (1 - level) * 9)
        let height = min(across * 0.1, 7) * (0.55 + stir * 0.9) * calm

        let back = surface(size, level, height, time * 1.7 + 2.1, 1.25, lift: height * 0.9)
        context.fill(back, with: .color(Palette.water.color.opacity(0.42)))

        let front = surface(size, level, height, -time * 2.3, 1, lift: 0)
        let top = axis == .vertical ? CGPoint(x: 0, y: size.height * (1 - level)) : CGPoint(x: size.width * level, y: 0)
        let bottom = axis == .vertical ? CGPoint(x: 0, y: size.height) : .zero
        let water = Gradient(colors: [Palette.shallow.color, Palette.water.color, Palette.deep.color])
        context.fill(front, with: .linearGradient(water, startPoint: top, endPoint: bottom))

        // A thin line of foam on the waterline.
        if calm > 0.05 {
            var foam = context
            foam.clip(to: front)
            foam.stroke(front, with: .color(Palette.foam.color.opacity(0.85 * calm)), lineWidth: 2.5)
        }
    }

    private func surface(_ size: CGSize, _ level: Double, _ height: Double, _ phase: Double, _ rate: Double, lift: Double) -> Path {
        let length = axis == .vertical ? size.height : size.width
        let across = axis == .vertical ? size.width : size.height
        func point(_ along: Double, _ line: Double) -> CGPoint {
            axis == .vertical ? CGPoint(x: along, y: size.height - line) : CGPoint(x: line, y: along)
        }
        var path = Path()
        path.move(to: point(-4, -4))
        let steps = 32
        for step in 0...steps {
            let along = -4 + (across + 8) * Double(step) / Double(steps)
            let turn = along / max(across, 1) * .pi * 2 * rate
            let wave = sin(turn + phase) * 0.7 + sin(turn * 1.9 - phase * 0.6) * 0.3
            // Full means past the end, so no trough shows.
            path.addLine(to: point(along, length * level + (level >= 0.999 ? 5 : 0) + wave * height + lift))
        }
        path.addLine(to: point(across + 4, -4))
        path.closeSubpath()
        return path
    }
}
