#if os(macOS)
import AppKit
import SwiftUI
import Testing
@testable import SelkieSliders

/// Puts a slider in a real window and drags it with real mouse events.
@MainActor @Suite(.serialized) struct TouchTests {
    @Observable final class Model { var value = 0.5 }

    private struct Host: View {
        @Bindable var model: Model
        let axis: Axis
        let isOn: Bool
        let direction: LayoutDirection
        var body: some View {
            TideSlider(value: $model.value, axis: axis)
                .disabled(!isOn)
                .environment(\.layoutDirection, direction)
                .environment(\.slidersFrozenTime, 0)
        }
    }

    private final class KeyWindow: NSWindow { override var canBecomeKey: Bool { true } }

    @MainActor private final class Stage {
        let model = Model()
        let window: NSWindow

        init(axis: Axis = .vertical, isOn: Bool = true, direction: LayoutDirection = .leftToRight, forKeys: Bool = false) {
            _ = NSApplication.shared
            let size = axis == .vertical ? NSSize(width: 60, height: 200) : NSSize(width: 200, height: 60)
            // Only for the keyboard: the first click in a window that could be key, but isn't, only activates it.
            let kind = forKeys ? KeyWindow.self : NSWindow.self
            window = kind.init(contentRect: NSRect(origin: NSPoint(x: -4000, y: -4000), size: size), styleMask: [.borderless], backing: .buffered, defer: false)
            window.isReleasedWhenClosed = false
            window.contentView = NSHostingView(rootView: Host(model: model, axis: axis, isOn: isOn, direction: direction).frame(width: size.width, height: size.height))
            window.orderFrontRegardless()
            settle()
        }

        func settle() { RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.03)) }

        func mouse(_ type: NSEvent.EventType, _ x: Double, _ y: Double) {
            let event = NSEvent.mouseEvent(
                with: type, location: NSPoint(x: x, y: y), modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                windowNumber: window.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: 1
            )!
            window.sendEvent(event)
            settle()
        }

        func drag(from: (Double, Double), to: (Double, Double)) {
            mouse(.leftMouseDown, from.0, from.1)
            for step in 1...6 {
                let part = Double(step) / 6
                mouse(.leftMouseDragged, from.0 + (to.0 - from.0) * part, from.1 + (to.1 - from.1) * part)
            }
            mouse(.leftMouseUp, to.0, to.1)
        }

        func press(_ key: Int, code: UInt16) {
            for type in [NSEvent.EventType.keyDown, .keyUp] {
                let text = String(UnicodeScalar(key)!)
                window.sendEvent(NSEvent.keyEvent(
                    with: type, location: .zero, modifierFlags: key > 0xF000 ? [.function, .numericPad] : [], timestamp: ProcessInfo.processInfo.systemUptime,
                    windowNumber: window.windowNumber, context: nil, characters: text, charactersIgnoringModifiers: text, isARepeat: false, keyCode: code
                )!)
                settle()
            }
        }

        func close() { window.orderOut(nil); window.contentView = nil }
    }

    @Test func draggingMovesItByTheSameDistanceWithoutAJump() {
        let stage = Stage(); defer { stage.close() }
        stage.drag(from: (30, 20), to: (30, 70))   // starts far below the waterline
        #expect(abs(stage.model.value - 0.75) < 0.02)
        stage.drag(from: (30, 150), to: (30, 50))
        #expect(abs(stage.model.value - 0.25) < 0.02)
        stage.drag(from: (30, 100), to: (30, -300))
        #expect(stage.model.value == 0)
    }

    @Test func aTapGoesThere() {
        let stage = Stage(); defer { stage.close() }
        stage.mouse(.leftMouseDown, 30, 160)
        #expect(stage.model.value == 0.5)
        stage.mouse(.leftMouseUp, 30, 160)
        #expect(abs(stage.model.value - 0.8) < 0.02)
    }

    @Test func sidewaysAndMirrored() {
        let stage = Stage(axis: .horizontal); defer { stage.close() }
        stage.drag(from: (20, 30), to: (60, 30))
        #expect(abs(stage.model.value - 0.7) < 0.02)
        let mirrored = Stage(axis: .horizontal, direction: .rightToLeft); defer { mirrored.close() }
        mirrored.drag(from: (20, 30), to: (60, 30))
        #expect(abs(mirrored.model.value - 0.3) < 0.02)
    }

    @Test func arrowKeysNudgeIt() {
        let stage = Stage(forKeys: true); defer { stage.close() }
        stage.window.makeKey()
        stage.window.selectNextKeyView(nil)
        stage.settle()
        stage.press(NSUpArrowFunctionKey, code: 126)
        stage.press(NSUpArrowFunctionKey, code: 126)
        #expect(abs(stage.model.value - 0.6) < 0.001)
        stage.press(NSDownArrowFunctionKey, code: 125)
        #expect(abs(stage.model.value - 0.55) < 0.001)
    }

    @Test func aDisabledSliderStaysPut() {
        let stage = Stage(isOn: false); defer { stage.close() }
        stage.drag(from: (30, 50), to: (30, 150))
        #expect(stage.model.value == 0.5)
    }
}
#endif
