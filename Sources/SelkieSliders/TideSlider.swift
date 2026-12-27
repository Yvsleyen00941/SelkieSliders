import SwiftUI

/// A slider drawn as a tide: the water rises as the value does. Made for volume.
///
/// ```swift
/// TideSlider("Volume", value: $volume)
///     .frame(width: 64, height: 240)
/// ```
public struct TideSlider: View {
    private let slider: EdgeSlider<TideFill>

    /// - Parameters:
    ///   - title: What VoiceOver calls it. It isn't drawn.
    ///   - value: The value to change.
    ///   - range: The values at the bottom and the top.
    ///   - step: The distance between two stops. Leave it out to slide freely.
    ///   - axis: `.vertical` rises, `.horizontal` rolls in from the leading side.
    ///   - cornerRadius: How round the track is, up to a full capsule.
    public init<V: BinaryFloatingPoint>(
        _ title: LocalizedStringKey = "Volume", value: Binding<V>, in range: ClosedRange<V> = 0...1, step: V? = nil,
        axis: Axis = .vertical, cornerRadius: CGFloat = 18
    ) {
        slider = EdgeSlider(
            title: Text(title), value: Binding { Double(value.wrappedValue) } set: { value.wrappedValue = V($0) },
            scale: Scale(lower: Double(range.lowerBound), upper: Double(range.upperBound), step: step.map { Double($0) }),
            axis: axis, cornerRadius: cornerRadius, glow: Palette.water.color
        ) { level, stir in TideFill(level: level, stir: stir, axis: axis) }
    }

    public var body: some View { slider }
}

/// A slider drawn as a sky: stars at the bottom, a sun that climbs, plain day at the top. Made for brightness.
///
/// ```swift
/// SunSlider("Brightness", value: $brightness)
///     .frame(width: 64, height: 240)
/// ```
public struct SunSlider: View {
    private let slider: EdgeSlider<SkyFill>

    /// - Parameters:
    ///   - title: What VoiceOver calls it. It isn't drawn.
    ///   - value: The value to change.
    ///   - range: The values at the bottom and the top.
    ///   - step: The distance between two stops. Leave it out to slide freely.
    ///   - axis: `.vertical` climbs, `.horizontal` follows a shallow arc from the leading side.
    ///   - cornerRadius: How round the track is, up to a full capsule.
    public init<V: BinaryFloatingPoint>(
        _ title: LocalizedStringKey = "Brightness", value: Binding<V>, in range: ClosedRange<V> = 0...1, step: V? = nil,
        axis: Axis = .vertical, cornerRadius: CGFloat = 18
    ) {
        slider = EdgeSlider(
            title: Text(title), value: Binding { Double(value.wrappedValue) } set: { value.wrappedValue = V($0) },
            scale: Scale(lower: Double(range.lowerBound), upper: Double(range.upperBound), step: step.map { Double($0) }),
            axis: axis, cornerRadius: cornerRadius, glow: Palette.glow.color
        ) { level, _ in SkyFill(level: level, axis: axis) }
    }

    public var body: some View { slider }
}

#Preview("Sliders") {
    @Previewable @State var volume = 0.6
    @Previewable @State var brightness = 0.7
    VStack(spacing: 28) {
        HStack(spacing: 28) {
            SunSlider(value: $brightness).frame(width: 72)
            TideSlider(value: $volume).frame(width: 72)
        }
        .frame(height: 260)
        SunSlider(value: $brightness, axis: .horizontal).frame(height: 44)
        TideSlider(value: $volume, axis: .horizontal).frame(height: 44)
    }
    .padding(40)
    .frame(width: 320)
}
