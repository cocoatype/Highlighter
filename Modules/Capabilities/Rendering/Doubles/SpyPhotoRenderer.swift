//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics
import ImageIO

import Redactions
import Rendering

/// Records how it's asked to render, and returns the image unchanged.
public actor SpyPhotoRenderer: PhotoRenderer {
    public init() {}

    public private(set) var orientation: CGImagePropertyOrientation?
    public private(set) var scale: CGFloat?
    public private(set) var redactions: [Redaction]?

    public func render(
        image: CGImage,
        orientation: CGImagePropertyOrientation,
        scale: CGFloat,
        redactions: [Redaction]
    ) async throws -> CGImage {
        self.orientation = orientation
        self.scale = scale
        self.redactions = redactions
        return image
    }

    public nonisolated func render(imageSource: CGImageSource, redactions: [Redaction]) async throws -> CGImage {
        throw PhotoRenderError.noCGImage
    }
}
