//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit
import Testing

import DesignSystem
import Geometry
import Redactions

@testable import Documents

@MainActor
struct TextOverlayViewTests {
    @Test func drawsShapes() throws {
        let view = TextOverlayView()
        view.redactions = [
            Redaction(rgb: RGB(hex: 0x000000), parts: [
                .shape(Shape(
                    bottomLeft: CGPoint(x: 0, y: 100),
                    bottomRight: CGPoint(x: 200, y: 100),
                    topLeft: CGPoint(x: 0, y: 0),
                    topRight: CGPoint(x: 200, y: 0)
                )),
            ]),
        ]

        let bitmap = try #require(NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: 40,
            pixelsHigh: 20,
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .deviceRGB,
            bytesPerRow: 0,
            bitsPerPixel: 0
        ))
        // draw a 400 by 200 image at a tenth of its size. The view is transparent, so it can't be cached as a bitmap.
        let context = try #require(NSGraphicsContext(bitmapImageRep: bitmap))
        context.cgContext.scaleBy(x: 0.1, y: 0.1)
        NSGraphicsContext.saveGraphicsState()
        defer { NSGraphicsContext.restoreGraphicsState() }
        NSGraphicsContext.current = context
        view.draw(CGRect(x: 0, y: 0, width: 400, height: 200))

        // this context isn't flipped like the view is, so the top of the image is at the bottom of the bitmap
        #expect(bitmap.colorAt(x: 10, y: 15)?.alphaComponent == 1)
        #expect(bitmap.colorAt(x: 10, y: 5)?.alphaComponent == 0)
        #expect(bitmap.colorAt(x: 30, y: 15)?.alphaComponent == 0)
    }
}
#endif
