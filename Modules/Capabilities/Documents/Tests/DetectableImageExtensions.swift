//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import CoreGraphics
import Testing

import Detections

extension DetectableImage {
    static func blank(width: Int, height: Int) throws -> DetectableImage {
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
