//  Created by Geoff Pado on 6/26/25.
//  Copyright © 2025 Cocoatype, LLC. All rights reserved.

import CoreGraphics
import ImageIO

import Redactions

public protocol PhotoRenderer: Sendable {
    /// Renders `redactions` on top of `image`.
    ///
    /// - Parameters:
    ///   - orientation: How `image` should be rotated to display upright.
    ///   - scale: The number of pixels in the result for each pixel in `image`.
    func render(
        image: CGImage,
        orientation: CGImagePropertyOrientation,
        scale: CGFloat,
        redactions: [Redaction]
    ) async throws -> CGImage

    func render(imageSource: CGImageSource, redactions: [Redaction]) async throws -> CGImage
}
