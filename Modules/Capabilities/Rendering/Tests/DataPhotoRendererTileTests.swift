//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics
import ImageIO
import Testing

import DesignSystem
import Geometry

@testable import Redactions
@testable import Rendering

struct DataPhotoRendererTileTests {
    private let renderer = DataPhotoRenderer()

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
}
