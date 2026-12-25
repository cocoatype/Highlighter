//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics
import ImageIO
import Testing
import UniformTypeIdentifiers

#if canImport(UIKit)
import UIKit
#endif

import DesignSystem
import Geometry

@testable import Redactions
@testable import Rendering

struct DataPhotoRendererTests {
    private let renderer = DataPhotoRenderer()

    // MARK: Orientation

    // Mirrored orientations are rotated, but not flipped.
    @Test(arguments: [
        (CGImagePropertyOrientation.up, [Pixel.red, .green, .blue, .white]),
        (.upMirrored, [.red, .green, .blue, .white]),
        (.down, [.white, .blue, .green, .red]),
        (.downMirrored, [.white, .blue, .green, .red]),
        (.right, [.blue, .red, .white, .green]),
        (.leftMirrored, [.blue, .red, .white, .green]),
        (.left, [.green, .white, .red, .blue]),
        (.rightMirrored, [.green, .white, .red, .blue]),
    ])
    func orientationRotatesImage(orientation: CGImagePropertyOrientation, expectedQuadrants: [Pixel]) throws {
        let image = try Self.quadrantImage(width: 40, height: 40)

        let result = try renderer.render(image: image, orientation: orientation, scale: 1, redactions: [])

        #expect(try Self.quadrants(of: result) == expectedQuadrants)
    }

    @Test(arguments: [CGImagePropertyOrientation.up, .right])
    func resultKeepsUnrotatedPixelSize(orientation: CGImagePropertyOrientation) throws {
        let image = try Self.quadrantImage(width: 60, height: 40)

        let result = try renderer.render(image: image, orientation: orientation, scale: 1, redactions: [])

        #expect(result.size == CGSize(width: 60, height: 40))
    }

    @Test func imageSourceUsesOrientationFromProperties() throws {
        let data = NSMutableData()
        let destination = try #require(CGImageDestinationCreateWithData(data, UTType.tiff.identifier as CFString, 1, nil))
        let properties = [kCGImagePropertyOrientation: CGImagePropertyOrientation.down.rawValue] as CFDictionary
        try CGImageDestinationAddImage(destination, Self.quadrantImage(width: 40, height: 40), properties)
        #expect(CGImageDestinationFinalize(destination))
        let imageSource = try #require(CGImageSourceCreateWithData(data, nil))

        let result = try renderer.render(imageSource: imageSource, redactions: [])

        #expect(result.size == CGSize(width: 40, height: 40))
        #expect(try Self.quadrants(of: result) == [.white, .blue, .green, .red])
    }

    // MARK: Scale

    @Test(arguments: [
        (1, CGSize(width: 41, height: 21)),
        (1.5, CGSize(width: 62, height: 32)),
        (2, CGSize(width: 82, height: 42)),
        (3, CGSize(width: 123, height: 63)),
    ] as [(CGFloat, CGSize)])
    func scaleMultipliesPixelSize(scale: CGFloat, expectedSize: CGSize) throws {
        let image = try Self.quadrantImage(width: 41, height: 21)

        let result = try renderer.render(image: image, orientation: .up, scale: scale, redactions: [])

        #expect(result.size == expectedSize)
        #expect(try Self.quadrants(of: result) == [.red, .green, .blue, .white])
    }

    // MARK: Tiles

    // 10 rows fit in a tile, so these have several tiles: an even number of them, a few extra rows, and most of a tile.
    @Test(arguments: [30, 31, 32, 33, 39, 100, 102], [1, 2] as [CGFloat])
    func tilesKeepEveryRowInPlace(height: Int, scale: CGFloat) throws {
        let image = try Self.gradientImage(width: 40, height: height)
        let renderer = DataPhotoRenderer(maximumTilePixels: 40 * 10)

        let result = try renderer.render(image: image, orientation: .up, scale: scale, redactions: [])

        let pixels = try PixelReader(result)
        // neighboring rows differ by 2, so a row in the wrong place isn't within the tolerance
        let misplacedRows = (0..<height).filter { y in
            [0, 39].contains { x in
                let pixel = pixels[Int((CGFloat(x) + 0.5) * scale), Int((CGFloat(y) + 0.5) * scale)]
                return pixel.isClose(to: Self.gradientPixel(x: x, y: y), tolerance: 1) == false
            }
        }
        #expect(misplacedRows.isEmpty)
    }

    // Odd sizes put the edges of rotated tiles between pixels.
    @Test(arguments: [
        CGImagePropertyOrientation.up, .down, .left, .right,
    ], [(60, 40), (40, 60), (61, 40), (40, 61)])
    func tilesMatchDrawingTheWholeImage(orientation: CGImagePropertyOrientation, size: (width: Int, height: Int)) throws {
        let image = try Self.gradientImage(width: size.width, height: size.height, alpha: 0.5)
        let tiledRenderer = DataPhotoRenderer(maximumTilePixels: size.width * 10)

        let result = try tiledRenderer.render(image: image, orientation: orientation, scale: 1, redactions: [])

        let expected = try renderer.render(image: image, orientation: orientation, scale: 1, redactions: [])
        let (pixels, expectedPixels) = try (PixelReader(result), PixelReader(expected))
        let mismatches = (0..<size.height).flatMap { y in
            (0..<size.width).filter { x in
                // the outer edges are also between pixels, and their antialiasing is slightly different where tiles overlap
                [0, 128].contains(expectedPixels[x, y].alpha)
                    && pixels[x, y].isClose(to: expectedPixels[x, y], tolerance: 1) == false
            }.map { x in "\(x), \(y)" }
        }
        #expect(mismatches.isEmpty)
    }

    @Test func imagesWithOneRowAreDrawn() throws {
        let image = try Self.gradientImage(width: 5, height: 1)

        let result = try renderer.render(image: image, orientation: .up, scale: 1, redactions: [])

        #expect(try PixelReader(result)[3, 0].isClose(to: Self.gradientPixel(x: 3, y: 0), tolerance: 1))
    }

    @Test(arguments: [CGImagePropertyOrientation.up, .down], [(100, 60), (60, 100)])
    func redactionsCoverTheSameContentInTiledImages(
        orientation: CGImagePropertyOrientation,
        size: (width: Int, height: Int)
    ) throws {
        // the content to redact is the only red in the image, and redactions are positioned in the upright image
        let secret = CGRect(x: 20, y: 8, width: 20, height: 12)
        let source = orientation == .up ? secret : CGRect(
            x: CGFloat(size.width) - secret.maxX,
            y: CGFloat(size.height) - secret.maxY,
            width: secret.width,
            height: secret.height
        )
        let image = try Self.image(width: size.width, height: size.height) { context in
            context.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
            context.fill(CGRect(
                x: source.minX,
                y: CGFloat(size.height) - source.maxY,
                width: source.width,
                height: source.height
            ))
        }
        let shape = Shape(
            bottomLeft: CGPoint(x: secret.minX, y: secret.maxY),
            bottomRight: CGPoint(x: secret.maxX, y: secret.maxY),
            topLeft: CGPoint(x: secret.minX, y: secret.minY),
            topRight: CGPoint(x: secret.maxX, y: secret.minY)
        )
        let redaction = Redaction(rgb: RGB(hex: 0x0000FF), parts: [.shape(shape)])
        let tiledRenderer = DataPhotoRenderer(maximumTilePixels: size.width * 10)

        let result = try tiledRenderer.render(image: image, orientation: orientation, scale: 1, redactions: [redaction])

        let pixels = try PixelReader(result)
        #expect(pixels[30, 14] == .blue)
        let uncoveredRows = (0..<size.height).filter { y in
            (0..<size.width).contains { x in pixels[x, y].red > pixels[x, y].blue }
        }
        #expect(uncoveredRows.isEmpty)
    }

    // MARK: Pixel Format

    @Test func resultIsDeviceRGB() throws {
        let image = try Self.quadrantImage(width: 40, height: 40)

        let result = try renderer.render(image: image, orientation: .up, scale: 1, redactions: [])

        #expect(result.colorSpace == CGColorSpaceCreateDeviceRGB())
        #expect(result.bitsPerComponent == 8)
        #expect(result.alphaInfo == .premultipliedFirst)
        #expect(result.byteOrderInfo == .order32Little)
    }

    #if canImport(UIKit)
    @Test(arguments: [1, 1.3, 1.5, 2, 3] as [CGFloat])
    func imageContextMatchesUIKit(scale: CGFloat) throws {
        let size = CGSize(width: 41, height: 21)
        UIGraphicsBeginImageContextWithOptions(size, false, scale)
        defer { UIGraphicsEndImageContext() }
        let expected = try #require(UIGraphicsGetCurrentContext())

        let context = try renderer.createImageContext(size: size, scale: scale)

        #expect(context.width == expected.width)
        #expect(context.height == expected.height)
        #expect(context.ctm == expected.ctm)
        #expect(context.colorSpace == expected.colorSpace)
        #expect(context.bitmapInfo == expected.bitmapInfo)
        #expect(context.interpolationQuality == expected.interpolationQuality)
    }
    #endif

    // MARK: Redactions

    @Test(arguments: [1, 2] as [CGFloat])
    func shapeRedactionIsFilledWithColor(scale: CGFloat) throws {
        let image = try Self.quadrantImage(width: 100, height: 100)
        let shape = Shape(
            bottomLeft: CGPoint(x: 30, y: 30),
            bottomRight: CGPoint(x: 70, y: 30),
            topLeft: CGPoint(x: 30, y: 10),
            topRight: CGPoint(x: 70, y: 10)
        )
        let redaction = Redaction(rgb: RGB(hex: 0xFF00FF), parts: [.shape(shape)])

        let result = try renderer.render(image: image, orientation: .up, scale: scale, redactions: [redaction])

        let pixels = try PixelReader(result)
        func pixel(x: CGFloat, y: CGFloat) -> Pixel { pixels[Int(x * scale), Int(y * scale)] }
        #expect(pixel(x: 35, y: 20) == .magenta)
        #expect(pixel(x: 65, y: 20) == .magenta)
        // The same distance from the bottom, to check that the redaction isn't upside down.
        #expect(pixel(x: 35, y: 80) == .blue)
        #expect(pixel(x: 65, y: 80) == .white)
    }

    // The image is red on the left and green on the right, so the brush's color adds blue to the left and red to the
    // right, even where it's partly transparent.
    @Test func shapeRedactionHasBrushEnds() throws {
        let image = try Self.quadrantImage(width: 100, height: 100)
        let shape = Shape(
            bottomLeft: CGPoint(x: 30, y: 30),
            bottomRight: CGPoint(x: 70, y: 30),
            topLeft: CGPoint(x: 30, y: 10),
            topRight: CGPoint(x: 70, y: 10)
        )
        let redaction = Redaction(rgb: RGB(hex: 0xFF00FF), parts: [.shape(shape)])

        let result = try renderer.render(image: image, orientation: .up, scale: 1, redactions: [redaction])

        let pixels = try PixelReader(result)
        #expect(pixels[29, 20].blue > 100)
        #expect(pixels[70, 20].red > 100)
        #expect(pixels[20, 20] == .red)
        #expect(pixels[80, 20] == .green)
    }

    @Test func rotatedShapeRedactionIsRotatedWithItsBrushEnds() throws {
        let image = try Self.quadrantImage(width: 200, height: 200)
        let shape = Shape(
            bottomLeft: CGPoint(x: 40, y: 50),
            bottomRight: CGPoint(x: 120, y: 80),
            topLeft: CGPoint(x: 46, y: 34),
            topRight: CGPoint(x: 126, y: 64)
        )
        let redaction = Redaction(rgb: RGB(hex: 0xFF00FF), parts: [.shape(shape)])

        let result = try renderer.render(image: image, orientation: .up, scale: 1, redactions: [redaction])

        let pixels = try PixelReader(result)
        #expect(pixels[83, 57] == .magenta)
        #expect(pixels[48, 43] == .magenta)
        #expect(pixels[118, 70] == .magenta)
        // just past each end
        #expect(pixels[41, 45].blue > 100)
        #expect(pixels[124, 70].red > 100)
        // inside of the shape's bounding box, but outside of the shape
        #expect(pixels[46, 75] == .red)
        #expect(pixels[120, 40] == .green)
    }

    @Test func pathRedactionIsDrawnAlongPath() throws {
        let image = try Self.quadrantImage(width: 200, height: 200)
        let path = RedactionPath(
            elements: [.move(to: CGPoint(x: 80, y: 40)), .line(to: CGPoint(x: 120, y: 40))],
            lineWidth: 20,
            lineCapStyle: .butt,
            lineJoinStyle: .bevel,
            miterLimit: 10,
            flatness: 0.6,
            usesEvenOddFillRule: true
        )
        let redaction = Redaction(rgb: RGB(hex: 0xFF00FF), parts: [.path(path)])

        let result = try renderer.render(image: image, orientation: .up, scale: 1, redactions: [redaction])

        let pixels = try PixelReader(result)
        #expect(pixels[100, 40] == .magenta)
        // The same distance from the bottom, to check that the redaction isn't upside down.
        #expect(pixels[90, 160] == .blue)
    }

    // MARK: Helpers

    /// An image in which every pixel is a different color.
    private static func gradientImage(width: Int, height: Int, alpha: CGFloat = 1) throws -> CGImage {
        try image(width: width, height: height) { context in
            context.clear(CGRect(x: 0, y: 0, width: width, height: height))
            for y in 0..<height {
                for x in 0..<width {
                    let pixel = gradientPixel(x: x, y: y)
                    context.setFillColor(
                        red: CGFloat(pixel.red) / 255,
                        green: CGFloat(pixel.green) / 255,
                        blue: CGFloat(pixel.blue) / 255,
                        alpha: alpha
                    )
                    context.fill(CGRect(x: x, y: height - y - 1, width: 1, height: 1))
                }
            }
        }
    }

    private static func gradientPixel(x: Int, y: Int) -> Pixel {
        Pixel(red: UInt8(x * 4), green: UInt8(y * 2), blue: 255 - UInt8(y * 2), alpha: 255)
    }

    /// An image drawn over white, with its origin at the bottom left.
    private static func image(width: Int, height: Int, drawing: (CGContext) -> Void) throws -> CGImage {
        let context = try #require(CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        drawing(context)
        return try #require(context.makeImage())
    }

    /// An image whose quadrants are red and green on top, then blue and white on the bottom.
    private static func quadrantImage(width: Int, height: Int) throws -> CGImage {
        let context = try #require(CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        let size = CGSize(width: width / 2, height: height / 2)
        context.setFillColor(red: 1, green: 1, blue: 1, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: width, height: height))
        context.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
        context.fill(CGRect(origin: CGPoint(x: 0, y: size.height), size: size))
        context.setFillColor(red: 0, green: 1, blue: 0, alpha: 1)
        context.fill(CGRect(origin: CGPoint(x: size.width, y: size.height), size: size))
        context.setFillColor(red: 0, green: 0, blue: 1, alpha: 1)
        context.fill(CGRect(origin: .zero, size: size))
        return try #require(context.makeImage())
    }

    /// The pixels at the center of each quadrant: top left, top right, bottom left, bottom right.
    private static func quadrants(of image: CGImage) throws -> [Pixel] {
        let pixels = try PixelReader(image)
        let (left, right) = (image.width / 4, image.width * 3 / 4)
        let (top, bottom) = (image.height / 4, image.height * 3 / 4)
        return [pixels[left, top], pixels[right, top], pixels[left, bottom], pixels[right, bottom]]
    }
}
