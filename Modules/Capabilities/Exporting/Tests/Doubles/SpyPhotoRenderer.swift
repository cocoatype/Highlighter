//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics
import ImageIO

import Redactions
import Rendering

/// Records how it's asked to render, and returns the image unchanged.
actor SpyPhotoRenderer: PhotoRenderer {
    private(set) var orientation: CGImagePropertyOrientation?
    private(set) var scale: CGFloat?
    private(set) var redactions: [Redaction]?

    func render(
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

    nonisolated func render(imageSource: CGImageSource, redactions: [Redaction]) async throws -> CGImage {
        throw PhotoRenderError.noCGImage
    }
}
