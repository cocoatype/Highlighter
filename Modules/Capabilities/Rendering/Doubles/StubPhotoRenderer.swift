//  Created by Geoff Pado on 6/26/25.
//  Copyright © 2025 Cocoatype, LLC. All rights reserved.

import CoreGraphics
import ImageIO

import Redactions
import Rendering

public struct StubPhotoRenderer: PhotoRenderer {
    public init() {}

    public func render(
        image: CGImage,
        orientation: CGImagePropertyOrientation,
        scale: CGFloat,
        redactions: [Redaction]
    ) async throws -> CGImage {
        try stubImage()
    }

    public func render(imageSource: CGImageSource, redactions: [Redaction]) async throws -> CGImage {
        try stubImage()
    }

    private func stubImage() throws -> CGImage {
        let context = CGContext(
            data: nil,
            width: 20,
            height: 20,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )
        guard let image = context?.makeImage()
        else { throw StubPhotoRendererError.cannotCreateImage }

        return image
    }
}

enum StubPhotoRendererError: Error {
    case cannotCreateImage
}
