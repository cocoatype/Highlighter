//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics
import Foundation
import ImageIO
import Testing

enum TestImage {
    static let width = 61
    static let height = 40

    /// An image in the format that the renderer makes, with partly transparent stripes.
    static func make() throws -> CGImage {
        let context = try #require(CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
        ))
        for x in stride(from: 0, to: width, by: 4) {
            context.setFillColor(red: CGFloat(x) / CGFloat(width), green: 0.5, blue: 0.2, alpha: x.isMultiple(of: 8) ? 1 : 0.7)
            context.fill(CGRect(x: x, y: x / 2, width: 4, height: height))
        }
        return try #require(context.makeImage())
    }

    static func decode(_ data: Data) throws -> CGImage {
        let source = try #require(CGImageSourceCreateWithData(data as CFData, nil))
        return try #require(CGImageSourceCreateImageAtIndex(source, 0, nil))
    }
}
