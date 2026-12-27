import SwiftUI

/// Light as a sky, at a level from 0 to 1: stars when it's low, a sun that climbs, plain day when it's high.
///
/// It fills whatever frame you give it. Clip it to the shape you like.
public struct SkyFill: View, Animatable {
    private var level: Double
    private let axis: Axis

    @Environment(\.layoutDirection) private var direction

    /// - Parameters:
    ///   - level: How high the sun stands, 0 to 1.
    ///   - axis: Which way it climbs.
    public init(level: Double, axis: Axis = .vertical) {
        self.level = level
        self.axis = axis
    }

    nonisolated public var animatableData: Double {
        get { level }
        set { level = newValue }
    }

    public var body: some View {
        Canvas { context, size in draw(context, size) }
            .scaleEffect(x: axis == .horizontal && direction == .rightToLeft ? -1 : 1)
            .allowsHitTesting(false)
            .accessibilityHidden(true)
    }

    private func draw(_ context: GraphicsContext, _ size: CGSize) {
        let level = min(1, max(0, level))
        let bounds = Path(CGRect(origin: .zero, size: size))
        let sky = Gradient(colors: [Self.high(level).color, Self.low(level).color])
        context.fill(bounds, with: .linearGradient(sky, startPoint: .zero, endPoint: CGPoint(x: 0, y: size.height)))

        let across = axis == .vertical ? size.width : size.height
        let night = max(0, 1 - level * 2.2)
        if night > 0 {
            let scale = min(2, max(1, across / 40))
            for star in Self.stars {
                let centre = axis == .vertical
                    ? CGPoint(x: star.x * size.width, y: star.y * size.height)
                    : CGPoint(x: star.y * size.width, y: star.x * size.height)
                context.fill(Self.disc(centre, star.size * scale), with: .color(.white.opacity(night * star.glow)))
            }
        }

        let inset = across * 0.5
        let centre = axis == .vertical
            ? CGPoint(x: size.width / 2, y: size.height - inset - (size.height - inset * 2) * level)
            // A shallow arc, like the real thing.
            : CGPoint(x: inset + (size.width - inset * 2) * level, y: size.height * (0.56 - 0.12 * sin(level * .pi)))
        let shine = Gradient(colors: [Palette.sun.color.opacity(0.35 + level * 0.5), Palette.sun.color.opacity(0)])
        context.fill(bounds, with: .radialGradient(shine, center: centre, startRadius: 0, endRadius: across * (0.9 + level * 0.9)))

        let radius = across * 0.25
        let sun = Gradient(colors: [Tint(0xFFF7E6).color, Tint(0xFFC79A).mixed(with: Tint(0xFFE3AE), by: level).color])
        context.fill(Self.disc(centre, radius), with: .linearGradient(
            sun, startPoint: CGPoint(x: 0, y: centre.y - radius), endPoint: CGPoint(x: 0, y: centre.y + radius)
        ))
    }

    private static func disc(_ centre: CGPoint, _ radius: Double) -> Path {
        Path(ellipseIn: CGRect(x: centre.x - radius, y: centre.y - radius, width: radius * 2, height: radius * 2))
    }

    static func high(_ level: Double) -> Tint {
        level < 0.45
            ? Tint(0x1C2347).mixed(with: Tint(0x8793D6), by: level / 0.45)
            : Tint(0x8793D6).mixed(with: Tint(0x8DB6F6), by: (level - 0.45) / 0.55)
    }

    static func low(_ level: Double) -> Tint {
        level < 0.45
            ? Tint(0x4B4579).mixed(with: Tint(0xF3AE8B), by: level / 0.45)
            : Tint(0xF3AE8B).mixed(with: Tint(0xFBE3CF), by: (level - 0.45) / 0.55)
    }

    private struct Star { let x, y, size, glow: Double }
    private static let stars: [Star] = [
        Star(x: 0.24, y: 0.07, size: 0.8, glow: 0.9), Star(x: 0.7, y: 0.15, size: 0.6, glow: 0.7), Star(x: 0.4, y: 0.27, size: 0.55, glow: 0.8),
        Star(x: 0.8, y: 0.38, size: 0.85, glow: 0.9), Star(x: 0.2, y: 0.47, size: 0.6, glow: 0.6), Star(x: 0.62, y: 0.57, size: 0.5, glow: 0.8),
        Star(x: 0.3, y: 0.68, size: 0.75, glow: 0.7), Star(x: 0.76, y: 0.76, size: 0.55, glow: 0.7), Star(x: 0.5, y: 0.88, size: 0.6, glow: 0.6),
    ]
}
