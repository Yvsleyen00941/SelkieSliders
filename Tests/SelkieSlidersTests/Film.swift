#if os(macOS)
import SwiftUI
import Testing
@testable import SelkieSliders

/// Draws the pictures for the README from the sliders themselves. Only runs when asked:
/// `SELKIE_FILM=<folder> swift test --filter Film`
@MainActor struct Film {
    nonisolated static let folder = ProcessInfo.processInfo.environment["SELKIE_FILM"]

    @Test(.enabled(if: folder != nil)) func film() throws {
        let folder = URL(fileURLWithPath: try #require(Self.folder))
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let frames = 25 * 9
        for frame in 0..<frames {
            try autoreleasepool { try save(Stage(time: Double(frame) / 25, size: .init(width: 960, height: 600)), scale: 1, to: folder.appending(path: String(format: "f%04d.png", frame))) }
        }
        for (name, scheme) in [("light", ColorScheme.light), ("dark", .dark)] {
            try save(Stage(time: 6.35, size: .init(width: 960, height: 600)).environment(\.colorScheme, scheme), scale: 2, to: folder.appending(path: "\(name).png"))
        }
    }

    private func save(_ view: some View, scale: Double, to url: URL) throws {
        let renderer = ImageRenderer(content: view)
        renderer.scale = scale
        let image = try #require(renderer.cgImage)
        let file = try #require(CGImageDestinationCreateWithURL(url as CFURL, "public.png" as CFString, 1, nil))
        CGImageDestinationAddImage(file, image, nil)
        #expect(CGImageDestinationFinalize(file))
    }
}

/// Nine seconds: the tide goes out and comes back, then the sun sets and rises. Starts and ends the same.
private struct Stage: View {
    let time: Double
    let size: CGSize
    @Environment(\.colorScheme) private var scheme

    private static let tide: [(Double, Double)] = [(0, 0.62), (0.7, 0.62), (1.9, 0.12), (2.3, 0.12), (3.7, 0.86), (4.1, 0.86), (4.4, 0.86), (8.0, 0.86), (8.8, 0.62), (9, 0.62)]
    private static let sun: [(Double, Double)] = [(0, 0.78), (4.7, 0.78), (6.2, 0.07), (6.8, 0.07), (8.1, 0.78), (9, 0.78)]

    private func at(_ time: Double, _ keys: [(Double, Double)]) -> Double {
        guard let next = keys.firstIndex(where: { $0.0 > time }), next > 0 else { return keys.last!.1 }
        let (from, to) = (keys[next - 1], keys[next])
        let part = (time - from.0) / (to.0 - from.0)
        return from.1 + (to.1 - from.1) * part * part * (3 - 2 * part)
    }

    private func speed(_ keys: [(Double, Double)]) -> Double { min(1, abs(at(time + 0.04, keys) - at(time - 0.04, keys)) * 22) }

    var body: some View {
        let volume = at(time, Self.tide), light = at(time, Self.sun)
        let dusk = 1 - min(1, light / 0.6)
        ZStack {
            LinearGradient(colors: [Tint(0xF7D3BF).mixed(with: Tint(0x3B3560), by: dusk * 0.9).color, Tint(0xC4D2F1).mixed(with: Tint(0x151A30), by: dusk * 0.9).color], startPoint: .topLeading, endPoint: .bottomTrailing)
            if scheme == .dark { Color.black.opacity(0.42) }
            HStack(alignment: .center, spacing: 74) {
                HStack(spacing: 34) {
                    SunSlider(value: .constant(light), cornerRadius: 34).frame(width: 92)
                    TideFill(level: volume, stir: speed(Self.tide))
                        .background(.white.opacity(0.28))
                        .clipShape(.rect(cornerRadius: 34, style: .continuous))
                        .overlay { RoundedRectangle(cornerRadius: 34, style: .continuous).strokeBorder(.white.opacity(0.5)) }
                        .frame(width: 92)
                }
                .frame(height: 400)
                VStack(spacing: 30) {
                    SunSlider(value: .constant(light), axis: .horizontal, cornerRadius: 28).frame(height: 56)
                    TideFill(level: volume, stir: speed(Self.tide), axis: .horizontal)
                        .background(.white.opacity(0.28))
                        .clipShape(.rect(cornerRadius: 28, style: .continuous))
                        .overlay { RoundedRectangle(cornerRadius: 28, style: .continuous).strokeBorder(.white.opacity(0.5)) }
                        .frame(height: 56)
                }
                .frame(width: 380)
            }
            fingers
        }
        .frame(width: size.width, height: size.height)
        .environment(\.slidersFrozenTime, time)
    }

    @ViewBuilder private var fingers: some View {
        let rows: [(Double, [(Double, Double)], Double, Double)] = [(332, Self.tide, 0.35, 4.2), (206, Self.sun, 4.4, 8.3)]
        ForEach(rows.indices, id: \.self) { index in
            let (left, keys, start, end) = rows[index]
            let show = min(1, max(0, (time - start) / 0.25)) * min(1, max(0, (end - time) / 0.25))
            // The finger moves with the level, from where it landed.
            let y = 300 + 200 - at(time, keys) * 400 + (index == 0 ? 46 : -10)
            Circle().fill(.white.opacity(0.5)).overlay { Circle().strokeBorder(.white, lineWidth: 2) }
                .shadow(color: .black.opacity(0.22), radius: 7, y: 3)
                .frame(width: 44, height: 44).scaleEffect(0.6 + 0.4 * show).opacity(show)
                .position(x: left, y: min(480, max(120, y)))
        }
    }
}
#endif
