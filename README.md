# SelkieSliders

[![Swift](https://img.shields.io/badge/Swift-6-orange?style=flat-square&logo=swift)](https://swift.org)
[![Platforms](https://img.shields.io/badge/Platforms-macOS%2014%20%C2%B7%20iOS%2017%20%C2%B7%20visionOS-lightgrey?style=flat-square&logo=apple)](Package.swift)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg?style=flat-square)](LICENSE)

**Two SwiftUI sliders: volume as a tide, brightness as the sun.** The water rises, gets rough while you drag and has a
line of foam. The sun climbs from a sky full of stars to plain day. No dependencies.

![A finger slides the tide out and back in, then lowers the sun until the stars come out](docs/sliders.webp)

They come from [Selkie](https://yorben.me/selkie/), a free Mac app that turns the edges of your trackpad into these two
sliders.

## Install

In Xcode: File → Add Package Dependencies, and paste

```
https://github.com/Yvsleyen00941/SelkieSliders
```

Or in `Package.swift`:

```swift
.package(url: "https://github.com/Yvsleyen00941/SelkieSliders", from: "1.0.0")
```

## Use

```swift
import SelkieSliders

struct Controls: View {
    @State private var volume = 0.6
    @State private var brightness = 0.7

    var body: some View {
        HStack(spacing: 28) {
            SunSlider("Brightness", value: $brightness)
            TideSlider("Volume", value: $volume)
        }
        .frame(width: 172, height: 260)
    }
}
```

A slider takes the size you give it. Everything else is optional:

```swift
TideSlider("Volume", value: $percent, in: 0...100, step: 5)
SunSlider("Warmth", value: $kelvin, in: 2700...6500, axis: .horizontal, cornerRadius: 22)
```

| Parameter | What it does | Default |
|---|---|---|
| `title` | What VoiceOver calls it. It isn't drawn. | `"Volume"`, `"Brightness"` |
| `value` | Any `Double`, `Float` or `CGFloat` binding | |
| `in` | The values at the bottom and the top | `0...1` |
| `step` | The distance between two stops | slides freely |
| `axis` | `.vertical` or `.horizontal` | `.vertical` |
| `cornerRadius` | How round the track is, up to a full capsule | `18` |

Only want the picture, for a progress bar, a meter or a widget?

```swift
TideFill(level: 0.4).clipShape(.capsule)
SkyFill(level: 0.8, axis: .horizontal).clipShape(.rect(cornerRadius: 16))
```

`TideFill` also takes `stir`, from 0 for calm water to 1 for a finger moving through it.

## How they behave

- **They never jump.** Put your finger down anywhere and the level moves by as much as your finger does, like in Control
  Center. A tap without moving goes to where you tapped.
- **You feel them.** There's a tick at every step, or at every 5 percent on a free slider, on a Force Touch trackpad and
  on iPhone.
- **VoiceOver, Voice Control and Switch Control see a normal slider.** The arrow keys work too.
- **Reduce Motion stops the waves.** Calm water draws at 30 frames a second, water you're dragging at 60, and a slider
  that is empty or full stops drawing altogether.
- **Right-to-left** layouts mirror the horizontal ones.

| Light | Dark |
|---|---|
| ![Both sliders by day](docs/light.webp) | ![Both sliders at dusk](docs/dark.webp) |

## Good to know

- Needs macOS 14, iOS 17 or visionOS 1, and Swift 6 (Xcode 16 or later).
- Tested on macOS, with real mouse drags and key presses in a real window. It compiles for iOS, Mac Catalyst and
  visionOS, but hasn't been tried on an iPhone or a Vision Pro yet. If you do, tell me how it went in an
  [issue](https://github.com/Yvsleyen00941/SelkieSliders/issues).
- The pictures above are drawn by the sliders themselves: `SELKIE_FILM=<folder> swift test --filter Film`.

## Want them on your trackpad?

[Selkie](https://github.com/Yvsleyen00941/Selkie) is free and open source, for macOS 26 and later. Hold right ⌘ and slide
along the edge of the trackpad: the tide is on the right, the sun is on the left.

```sh
brew install --cask Yvsleyen00941/tap/selkie
```

## License

[MIT](LICENSE). Made with the help of AI (Claude).
