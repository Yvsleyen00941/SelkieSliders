import SwiftUI

/// A plain colour that can be mixed on any system version.
struct Tint: Equatable {
    var red, green, blue: Double

    init(_ hex: UInt32) {
        red = Double((hex >> 16) & 0xFF) / 255
        green = Double((hex >> 8) & 0xFF) / 255
        blue = Double(hex & 0xFF) / 255
    }

    func mixed(with other: Tint, by amount: Double) -> Tint {
        let part = min(1, max(0, amount))
        var mix = self
        mix.red += (other.red - red) * part
        mix.green += (other.green - green) * part
        mix.blue += (other.blue - blue) * part
        return mix
    }

    var color: Color { Color(.sRGB, red: red, green: green, blue: blue) }
}

enum Palette {
    static let shallow = Tint(0x8FB2F6)
    static let water = Tint(0x6D97EC)
    static let deep = Tint(0x4470CF)
    static let foam = Tint(0xE6EFFF)
    static let glow = Tint(0xEFA57F)
    static let sun = Tint(0xFFE9C4)
}

extension EnvironmentValues {
    /// Stands in for the clock when a picture has to come out the same every time.
    @Entry var slidersFrozenTime: Double? = nil
}
