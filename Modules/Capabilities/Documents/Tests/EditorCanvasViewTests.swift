//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit
import Testing

import Detections
import EditingEngine
import Geometry
import Redactions

@testable import Documents

@MainActor
struct EditorCanvasViewTests {
    @Test(arguments: [
        // the same shape as the image, at half size and double size
        (NSSize(width: 200, height: 100), CGRect(x: 0, y: 50, width: 100, height: 50)),
        (NSSize(width: 800, height: 400), CGRect(x: 0, y: 200, width: 400, height: 200)),
        // taller and wider than the image, so there's space around it
        (NSSize(width: 200, height: 300), CGRect(x: 0, y: 150, width: 100, height: 50)),
        (NSSize(width: 600, height: 100), CGRect(x: 200, y: 50, width: 100, height: 50)),
    ])
    func overlayFollowsTheImageAsTheCanvasResizes(canvasSize: NSSize, expectedRect: CGRect) {
        let size = CGSize(width: 400, height: 200)
        let canvas = EditorCanvasView(image: NSImage(size: size), pixelSize: size, redactionList: RedactionList())
        let topLeftQuarter = CGRect(x: 0, y: 0, width: 200, height: 100)

        // resize twice, because the overlay's scale is relative to the size before
        for size in [NSSize(width: 500, height: 500), canvasSize] {
            canvas.setFrameSize(size)
            canvas.layoutSubtreeIfNeeded()
        }

        #expect(canvas.textOverlayView.convert(topLeftQuarter, to: canvas) == expectedRect)
    }

    @Test func overlayFollowsAnImageWithDifferentHorizontalAndVerticalResolutions() {
        // 144 dpi horizontally and 72 dpi vertically, so the image is square when it's displayed
        let image = NSImage(size: NSSize(width: 200, height: 200))
        let canvas = EditorCanvasView(image: image, pixelSize: CGSize(width: 400, height: 200), redactionList: RedactionList())
        let topLeftQuarter = CGRect(x: 0, y: 0, width: 200, height: 100)

        canvas.setFrameSize(NSSize(width: 300, height: 100))
        canvas.layoutSubtreeIfNeeded()

        #expect(canvas.textOverlayView.convert(topLeftQuarter, to: canvas) == CGRect(x: 100, y: 50, width: 50, height: 50))
    }

    @Test func overlayCoversTextOnceDetectionAndRecognitionFinish() async throws {
        let canvas = EditorCanvasView(image: nil, pixelSize: CGSize(width: 400, height: 200), redactionList: RedactionList())
        let detector = StubTextDetector()
        let image = try Self.blankImage(width: 400, height: 200)

        canvas.recognizedTextObservations = try await detector.recognizeText(in: image)
        #expect(canvas.overlayTask == nil)

        canvas.textObservations = try await detector.detectText(in: image)
        await canvas.overlayTask?.value

        let shapes = canvas.textOverlayView.redactions.flatMap(\.parts).compactMap { part -> Shape? in
            guard case .shape(let shape) = part else { return nil }
            return shape
        }
        #expect(shapes.map(\.boundingBox) == [CGRect(x: 0, y: 100, width: 200, height: 100)])
    }

    private static func blankImage(width: Int, height: Int) throws -> DetectableImage {
        let context = try #require(CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        return try DetectableImage(cgImage: #require(context.makeImage()))
    }
}
#endif
