import SwiftUI

/// What both sliders share: the finger, the keys, the ticks and VoiceOver. Only the picture differs.
struct EdgeSlider<Fill: View>: View {
    let title: Text
    @Binding var value: Double
    let scale: Scale
    let axis: Axis
    let cornerRadius: CGFloat
    let glow: Color
    @ViewBuilder let fill: (_ level: Double, _ stir: Double) -> Fill

    @Environment(\.isEnabled) private var isEnabled
    @Environment(\.colorScheme) private var scheme
    @Environment(\.layoutDirection) private var direction
    @GestureState private var isDown = false
    @FocusState private var isFocused: Bool
    @State private var start: Double?
    @State private var hasMoved = false

    private var level: Double { scale.level(of: value) }

    var body: some View {
        GeometryReader { proxy in
            let shape = RoundedRectangle(cornerRadius: min(cornerRadius, min(proxy.size.width, proxy.size.height) / 2), style: .continuous)
            ZStack {
                shape.fill(.primary.opacity(0.06))
                fill(level, isDown ? 1 : 0)
                    .animation(.interactiveSpring(response: 0.16, dampingFraction: 0.9), value: level)
                    .animation(.smooth(duration: 0.6), value: isDown)
                    .clipShape(shape)
                shape.strokeBorder(.white.opacity(scheme == .dark ? 0.14 : 0.5), lineWidth: 0.75)
            }
            .shadow(color: glow.opacity(isDown ? 0.55 : 0), radius: 14)
            .animation(.smooth(duration: 0.3), value: isDown)
            .contentShape(shape)
            .gesture(slide(in: proxy.size))
        }
        .frame(minWidth: axis == .horizontal ? 80 : 24, minHeight: axis == .vertical ? 80 : 24)
        .opacity(isEnabled ? 1 : 0.45)
        .modifier(Ticks(notch: scale.notch(at: level), isOn: isDown))
        .focusable(isEnabled)
        .focused($isFocused)
        .modifier(ArrowKeys(axis: axis, isMirrored: isMirrored) { nudge($0) })
        // VoiceOver, Switch Control and Voice Control get a real slider.
        .accessibilityRepresentation {
            Slider(value: Binding { level } set: { value = scale.value(at: $0) }, in: 0...1, step: scale.nudge) { title }
        }
        .onChange(of: isDown) { _, down in
            // Also runs when the system takes the finger away, so nothing stays stuck.
            if !down { start = nil; hasMoved = false }
        }
    }

    private var isMirrored: Bool { axis == .horizontal && direction == .rightToLeft }

    private func slide(in size: CGSize) -> some Gesture {
        DragGesture(minimumDistance: 0)
            .updating($isDown) { _, state, _ in state = true }
            .onChanged { drag in
                if start == nil { start = level }
                guard hasMoved || hypot(drag.translation.width, drag.translation.height) > 3 else { return }
                hasMoved = true
                let distance = axis == .vertical ? -drag.translation.height : drag.translation.width * (isMirrored ? -1 : 1)
                let length = axis == .vertical ? size.height : size.width
                value = scale.value(at: scale.level(from: start ?? level, moved: distance, along: length))
            }
            .onEnded { drag in
                guard !hasMoved else { return }
                // A tap goes to where you tapped.
                let along = axis == .vertical ? 1 - drag.location.y / max(size.height, 1) : drag.location.x / max(size.width, 1)
                withAnimation(.smooth(duration: 0.45)) { value = scale.value(at: isMirrored ? 1 - along : along) }
            }
    }

    private func nudge(_ direction: Double) {
        withAnimation(.smooth(duration: 0.25)) { value = scale.value(at: level + scale.nudge * direction) }
    }
}

/// A small tick each time the level passes a notch, on hardware that can.
private struct Ticks: ViewModifier {
    let notch: Int
    let isOn: Bool

    func body(content: Content) -> some View {
        #if os(iOS)
        content.sensoryFeedback(trigger: notch) { _, _ in isOn ? .selection : nil }
        #elseif os(macOS)
        content.sensoryFeedback(trigger: notch) { _, _ in isOn ? .levelChange : nil }
        #else
        content
        #endif
    }
}

private struct ArrowKeys: ViewModifier {
    let axis: Axis
    let isMirrored: Bool
    let nudge: (Double) -> Void

    func body(content: Content) -> some View {
        content.onKeyPress(keys: axis == .vertical ? [.upArrow, .downArrow] : [.leftArrow, .rightArrow], phases: [.down, .repeat]) { press in
            let up = press.key == .upArrow || press.key == (isMirrored ? .leftArrow : .rightArrow)
            nudge(up ? 1 : -1)
            return .handled
        }
    }
}
