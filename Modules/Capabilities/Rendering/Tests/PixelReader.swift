//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics
import Foundation
import Testing

/// Reads the pixels of a rendered image, with the origin at the top left.
///
/// This reads the image's bytes directly, rather than redrawing it, so that color conversion can't hide a difference.
struct PixelReader {
    private let data: Data
    private let bytesPerRow: Int

    init(_ image: CGImage) throws {
        try #require(image.bitsPerPixel == 32)
        try #require(image.alphaInfo == .premultipliedFirst)
        try #require(image.byteOrderInfo == .order32Little)
        data = try #require(image.dataProvider?.data) as Data
        bytesPerRow = image.bytesPerRow
    }

    subscript(x: Int, y: Int) -> Pixel {
        let index = y * bytesPerRow + x * 4
        return Pixel(red: data[index + 2], green: data[index + 1], blue: data[index], alpha: data[index + 3])
    }
}
