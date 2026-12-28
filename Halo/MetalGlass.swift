import MetalKit
import SwiftUI

/// What is in the glass. Every value goes from 0 to 1, so any sky can turn into any other.
/// Laid out exactly like `Weather` in Orb.shader.txt.
struct Weather: Equatable {
    /// Where the sun is: 0 at sunrise, 1 at sunset.
    var day: Float = 0.3
    var cloud: Float = 0.05
    var rain: Float = 0
    var night: Float = 0
    var storm: Float = 0
    var snow: Float = 0
    var fog: Float = 0
    /// Gives every orb its own clouds.
    var seed: Float = 0
}

/// Laid out exactly like `Scene` in Orb.shader.txt.
struct GlassScene: Equatable {
    var size = SIMD2<Float>(1, 1)
    var tilt = SIMD2<Float>(0, 0)
    var radius: Float = 1
    var time: Float = 0
    /// How dark the page behind the glass is.
    var dark: Float = 0
    /// How far the first orb has moved aside for the second.
    var slide: Float = 0
    var first = Weather()
    var second = Weather(seed: -1)
}

struct MetalGlass: UIViewRepresentable {
    var scene: GlassScene
    var still: Bool
    var paused: Bool

    func makeCoordinator() -> Painter { Painter() }

    func makeUIView(context: Context) -> MTKView {
        let view = MTKView(frame: .zero, device: context.coordinator.device)
        view.delegate = context.coordinator
        view.isOpaque = false
        view.backgroundColor = .clear
        view.clearColor = MTLClearColor(red: 0, green: 0, blue: 0, alpha: 0)
        view.colorPixelFormat = .bgra8Unorm
        view.preferredFramesPerSecond = 60
        view.isUserInteractionEnabled = false
        return view
    }

    func updateUIView(_ view: MTKView, context: Context) {
        let painter = context.coordinator
        let changed = painter.scene != scene
        painter.scene = scene
        painter.still = still
        view.enableSetNeedsDisplay = still
        view.isPaused = still || paused
        if still && changed { view.setNeedsDisplay() }
    }
}

final class Painter: NSObject, MTKViewDelegate {
    /// One device and one program for every orb on screen.
    private static let device = MTLCreateSystemDefaultDevice()
    private static let queue = device?.makeCommandQueue()
    private static let pipeline = makePipeline()
    var device: MTLDevice? { Painter.device }
    var scene = GlassScene()
    var still = false
    private let start = CACurrentMediaTime()

    /// Compiled by the phone itself, so the project builds without Xcode's Metal add-on.
    private static func makePipeline() -> MTLRenderPipelineState? {
        guard let device, let file = Bundle.main.url(forResource: "Orb.shader", withExtension: "txt") else { return nil }
        do {
            let library = try device.makeLibrary(source: String(contentsOf: file, encoding: .utf8), options: nil)
            let plan = MTLRenderPipelineDescriptor()
            plan.vertexFunction = library.makeFunction(name: "corner")
            plan.fragmentFunction = library.makeFunction(name: "halo")
            plan.colorAttachments[0].pixelFormat = .bgra8Unorm
            return try device.makeRenderPipelineState(descriptor: plan)
        } catch {
            assertionFailure("Orb shader: \(error)")
            return nil
        }
    }

    func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {
        if still { view.setNeedsDisplay() }
    }

    func draw(in view: MTKView) {
        guard let pipeline = Painter.pipeline, let pass = view.currentRenderPassDescriptor, let drawable = view.currentDrawable,
              let buffer = Painter.queue?.makeCommandBuffer(),
              let encoder = buffer.makeRenderCommandEncoder(descriptor: pass) else { return }
        let size = view.drawableSize
        var frame = scene
        frame.size = SIMD2(Float(size.width), Float(size.height))
        frame.radius = Float(min(size.width * 0.40, size.height / 2.42))
        frame.time = Float(still ? 20 : CACurrentMediaTime() - start + 20)
        encoder.setRenderPipelineState(pipeline)
        encoder.setFragmentBytes(&frame, length: MemoryLayout<GlassScene>.stride, index: 0)
        encoder.drawPrimitives(type: .triangle, vertexStart: 0, vertexCount: 3)
        encoder.endEncoding()
        buffer.present(drawable)
        buffer.commit()
    }
}
