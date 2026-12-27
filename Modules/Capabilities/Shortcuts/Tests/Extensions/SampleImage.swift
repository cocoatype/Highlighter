//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics
import ImageIO
import Testing
import UniformTypeIdentifiers

enum SampleImage {
    static func cgImage(width: Int = 20, height: Int = 20) throws -> CGImage {
        let context = try #require(CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        return try #require(context.makeImage())
    }

    static func data(
        type: UTType = .png,
        width: Int = 20,
        height: Int = 20,
        properties: [CFString: any Sendable] = [:]
    ) throws -> Data {
        let data = NSMutableData()
        let destination = try #require(CGImageDestinationCreateWithData(data, type.identifier as CFString, 1, nil))
        try CGImageDestinationAddImage(destination, cgImage(width: width, height: height), properties as CFDictionary)
        try #require(CGImageDestinationFinalize(destination))
        return data as Data
    }
}
