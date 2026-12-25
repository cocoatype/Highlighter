//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics
import QuartzCore
import Testing

import Brushes
import DesignSystem
import Geometry

@testable import Redactions
@testable import Rendering

struct RedactionPathLayerTests {
    private static let shape = Shape(
        bottomLeft: CGPoint(x: 30, y: 60),
        bottomRight: CGPoint(x: 130, y: 60),
        topLeft: CGPoint(x: 30, y: 40),
        topRight: CGPoint(x: 130, y: 40)
    )

    /// An L-shaped stroke: across the top, then down the right side.
    private static let path = RedactionPath(
        elements: [
            .move(to: CGPoint(x: 100, y: 50)),
            .line(to: CGPoint(x: 200, y: 50)),
            .line(to: CGPoint(x: 200, y: 120)),
        ],
        lineWidth: 20,
        lineCapStyle: .butt,
        lineJoinStyle: .bevel,
        miterLimit: 10,
        flatness: 0.6,
        usesEvenOddFillRule: true
    )

    /// How far a pixel in the middle of a stroke can be from its color.
    ///
    /// Stamps have soft edges, and they're made at the main screen's scale, so overlapping stamps don't always add up to
    /// a fully opaque color on a 1x screen, or on a Mac without a screen.
    private static let stampTolerance = 10

    // MARK: Geometry

    @Test func shapeLayerCoversShapeAndBrushEnds() throws {
        let color = RGB(hex: 0xFF00FF).cgColor
        let (startImage, endImage) = try BrushStampFactory.brushImages(for: Self.shape, color: color, scale: 1)

        let layer = try RedactionPathLayer(part: .shape(Self.shape), color: color, scale: 1)

        #expect(layer.bounds == CGRect(x: 0, y: 0, width: 100 + startImage.width + endImage.width, height: 20))
        #expect(layer.position == CGPoint(x: 30, y: 40))
        #expect(layer.anchorPoint == CGPoint(x: Double(startImage.width) / 100, y: 0))
    }

    @Test func pathLayerCoversStrokeAndStamps() throws {
        let color = RGB(hex: 0xFF00FF).cgColor
        let stamp = try BrushStampFactory.brushStamp(scaledToHeight: 20, color: color)

        let layer = try RedactionPathLayer(part: .path(Self.path), color: color, scale: 1)

        // The stroke covers (100, 40) to (210, 120).
        #expect(layer.bounds == CGRect(x: 0, y: 0, width: 110 + stamp.width, height: 80 + stamp.height))
        #expect(layer.position == CGPoint(x: 100 - stamp.size.width / 2, y: 40 - stamp.size.height / 2))
        #expect(layer.anchorPoint == .zero)
    }

    // MARK: Drawing

    @Test func shapeLayerFillsShapeWithColor() throws {
        let layer = try RedactionPathLayer(part: .shape(Self.shape), color: RGB(hex: 0xFF00FF).cgColor, scale: 1)

        let pixels = try PixelReader(Self.image(of: layer))

        #expect(pixels[Int(layer.bounds.midX), 10] == .magenta)
    }

    @Test func shapeLayerKeepsWideGamutColor() throws {
        let colorSpace = try #require(CGColorSpace(name: CGColorSpace.displayP3))
        let extendedSRGB = try #require(CGColorSpace(name: CGColorSpace.extendedSRGB))
        let p3Red = try #require(CGColor(colorSpace: colorSpace, components: [1, 0, 0, 1]))
        let color = try #require(p3Red.converted(to: extendedSRGB, intent: .defaultIntent, options: nil))
        let layer = try RedactionPathLayer(part: .shape(Self.shape), color: color, scale: 1)

        let pixel = try PixelReader(Self.image(of: layer, colorSpace: colorSpace))[Int(layer.bounds.midX), 10]

        // Red that was clamped to sRGB would be around (234, 51, 35).
        #expect(pixel.red >= 254)
        #expect(pixel.green <= 1)
        #expect(pixel.blue <= 1)
    }

    @Test func pathLayerDrawsStampsAlongPath() throws {
        let color = RGB(hex: 0xFF00FF).cgColor
        let stamp = try BrushStampFactory.brushStamp(scaledToHeight: 20, color: color)
        let layer = try RedactionPathLayer(part: .path(Self.path), color: color, scale: 1)

        let pixels = try PixelReader(Self.image(of: layer))

        // Stamps are centered one stamp size in from the path's top left corner.
        #expect(pixels[stamp.width + 50, stamp.height].isClose(to: .magenta, tolerance: Self.stampTolerance))
        #expect(pixels[stamp.width + 100, stamp.height + 50].isClose(to: .magenta, tolerance: Self.stampTolerance))
        #expect(pixels[stamp.width + 40, stamp.height + 50].alpha == 0)
    }

    @Test func pathLayerIgnoresControlPointsWhenPositioningStamps() throws {
        // This curve's control point is at y = 0, but the curve itself only goes up to y = 50.
        let path = RedactionPath(
            elements: [
                .move(to: CGPoint(x: 100, y: 100)),
                .quadCurve(to: CGPoint(x: 200, y: 100), control: CGPoint(x: 150, y: 0)),
            ],
            lineWidth: 20,
            lineCapStyle: .butt,
            lineJoinStyle: .bevel,
            miterLimit: 10,
            flatness: 0.6,
            usesEvenOddFillRule: true
        )
        let color = RGB(hex: 0xFF00FF).cgColor
        let stamp = try BrushStampFactory.brushStamp(scaledToHeight: 20, color: color)
        let layer = try RedactionPathLayer(part: .path(path), color: color, scale: 1)

        let pixels = try PixelReader(Self.image(of: layer))

        #expect(pixels[stamp.width + 50, stamp.height].isClose(to: .magenta, tolerance: Self.stampTolerance))
    }

    // MARK: Helpers

    /// Draws a layer into a context with its origin at the top left.
    private static func image(of layer: RedactionPathLayer, colorSpace: CGColorSpace = CGColorSpaceCreateDeviceRGB()) throws -> CGImage {
        let context = try #require(CGContext(
            data: nil,
            width: Int(layer.bounds.width),
            height: Int(layer.bounds.height),
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
        ))
        context.translateBy(x: 0, y: CGFloat(context.height))
        context.scaleBy(x: 1, y: -1)
        layer.draw(in: context)
        return try #require(context.makeImage())
    }
}
