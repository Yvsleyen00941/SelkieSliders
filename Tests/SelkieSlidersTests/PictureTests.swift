import SwiftUI
import Testing
@testable import SelkieSliders

/// Draws the real views off screen and looks at the pixels.
@MainActor struct PictureTests {
    @Test func anEmptyTideHasNoWater() throws {
        let picture = try Picture(TideFill(level: 0), width: 40, height: 200)
        for y in stride(from: 5, to: 200, by: 10) { #expect(picture[20, y].alpha == 0) }
    }

    @Test func aFullTideReachesTheTop() throws {
        let picture = try Picture(TideFill(level: 1, stir: 1), width: 40, height: 200)
        for x in 0..<40 { #expect(picture[x, 0].alpha > 0.99) }
    }

    @Test(arguments: [0.25, 0.5, 0.75]) func theWaterStandsAtTheLevel(level: Double) throws {
        let picture = try Picture(TideFill(level: level), width: 40, height: 200)
        let line = Int(200 * (1 - level))
        #expect(picture[20, line + 14].alpha > 0.99)
        #expect(picture[20, line - 14].alpha == 0)
    }

    @Test func aHorizontalTideRollsInFromTheLeadingSide() throws {
        let left = try Picture(TideFill(level: 0.3, axis: .horizontal), width: 200, height: 40)
        #expect(left[10, 20].alpha > 0.99 && left[190, 20].alpha == 0)
        let right = try Picture(TideFill(level: 0.3, axis: .horizontal).environment(\.layoutDirection, .rightToLeft), width: 200, height: 40)
        #expect(right[190, 20].alpha > 0.99 && right[10, 20].alpha == 0)
    }

    @Test func theSunClimbsAndTheSkyGetsLighter() throws {
        let night = try Picture(SkyFill(level: 0), width: 40, height: 200)
        let day = try Picture(SkyFill(level: 1), width: 40, height: 200)
        #expect(night[20, 180].light > night[20, 60].light + 0.3)   // the sun is low
        #expect(day[20, 20].light > day[20, 120].light)             // the sun is high
        #expect(day[2, 100].light > night[2, 100].light + 0.3)
    }

    @Test func theSlidersDrawTheirValue() throws {
        let half = try Picture(TideSlider(value: .constant(50), in: 0...100), width: 40, height: 200)
        #expect(half[20, 150].blue > half[20, 150].red + 0.2)
        #expect(half[20, 50].alpha < 0.5)
        _ = try Picture(SunSlider(value: .constant(Float(0.3)), step: 0.1, axis: .horizontal), width: 200, height: 40)
    }
}

@MainActor struct Picture {
    struct Pixel { var red, green, blue, alpha: Double; var light: Double { (red + green + blue) / 3 } }
    private let width: Int
    private var bytes: [UInt8]

    init(_ view: some View, width: Int, height: Int) throws {
        self.width = width
        bytes = [UInt8](repeating: 0, count: width * height * 4)
        let renderer = ImageRenderer(content: view.frame(width: Double(width), height: Double(height)).environment(\.slidersFrozenTime, 1))
        renderer.scale = 1
        let image = try #require(renderer.cgImage)
        try #require(image.width == width && image.height == height)
        try bytes.withUnsafeMutableBytes { buffer in
            let context = try #require(CGContext(
                data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ))
            context.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        }
    }

    subscript(x: Int, y: Int) -> Pixel {
        let at = (y * width + x) * 4
        func part(_ offset: Int) -> Double { Double(bytes[at + offset]) / 255 }
        return Pixel(red: part(0), green: part(1), blue: part(2), alpha: part(3))
    }
}
