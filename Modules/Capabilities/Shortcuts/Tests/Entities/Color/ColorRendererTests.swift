//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics
import ImageIO
import Testing

import DesignSystem

@testable import Shortcuts

struct ColorRendererTests {
    @Test func drawsFilledCircleWithDarkerBorder() throws {
        let data = try ColorRenderer().data(for: RGB(hex: 0xFF8040))
        let source = try #require(CGImageSource.create(data))
        let image = try #require(CGImageSourceCreateImageAtIndex(source, 0, nil))

        #expect(source.type == .png)
        #expect(image.width == 72)
        #expect(image.height == 72)
        #expect(try pixel(x: 36, y: 36, in: image) == [255, 128, 64, 255])
        #expect(try pixel(x: 36, y: 1, in: image) == [204, 102, 51, 255])
        #expect(try pixel(x: 0, y: 0, in: image) == [0, 0, 0, 0])
    }

    private func pixel(x: Int, y: Int, in image: CGImage) throws -> [UInt8] {
        let colorSpace = try #require(CGColorSpace(name: CGColorSpace.sRGB))
        let context = try #require(CGContext(
            data: nil,
            width: 1,
            height: 1,
            bitsPerComponent: 8,
            bytesPerRow: 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.draw(image, in: CGRect(x: -x, y: y - image.height + 1, width: image.width, height: image.height))
        let data = try #require(context.data)
        return Array(UnsafeRawBufferPointer(start: data, count: 4))
    }
}
