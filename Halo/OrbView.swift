import SwiftUI

/// A glass orb with weather in it. Push it and the light inside leans.
struct OrbView: View {
    var weather: Weather
    var next: Weather?
    var slide = 0.0
    var dark: Double?
    var canTilt = true

    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var tilt = CGSize.zero

    var body: some View {
        Glass(weather: weather, next: next, slide: slide, dark: dark, tilt: tilt, still: reduceMotion)
            .contentShape(.circle)
            .gesture(push, isEnabled: canTilt)
            .accessibilityElement()
            .accessibilityAddTraits(.isImage)
    }

    private var push: some Gesture {
        DragGesture(minimumDistance: 4)
            .onChanged { drag in
                withAnimation(.interactiveSpring) {
                    tilt = CGSize(width: soft(drag.translation.width), height: soft(-drag.translation.height))
                }
            }
            .onEnded { _ in
                withAnimation(.spring(duration: 0.7, bounce: 0.3)) { tilt = .zero }
            }
    }

    /// Follows the finger, then resists the further it goes.
    private func soft(_ distance: Double) -> Double {
        let pull = distance / 120
        return pull / (1 + abs(pull) * 0.6)
    }
}

private struct Glass: View, Animatable {
    var weather: Weather
    var next: Weather?
    var slide: Double
    var dark: Double?
    var tilt: CGSize
    var still: Bool

    @Environment(\.colorScheme) private var scheme
    @Environment(\.scenePhase) private var phase

    var animatableData: CGSize.AnimatableData {
        get { tilt.animatableData }
        set { tilt.animatableData = newValue }
    }

    var body: some View {
        MetalGlass(
            scene: GlassScene(
                tilt: SIMD2(Float(tilt.width), Float(tilt.height)),
                dark: Float(dark ?? (scheme == .dark ? 1 : 0)),
                slide: Float(slide),
                first: weather,
                second: next ?? Weather(seed: -1)
            ),
            still: still,
            paused: phase == .background
        )
    }
}
