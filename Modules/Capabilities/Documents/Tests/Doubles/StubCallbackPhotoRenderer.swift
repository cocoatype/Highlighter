//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import CoreGraphics
import ImageIO

import Redactions
import Rendering

/// Calls a closure before every render, then renders with another renderer.
struct StubCallbackPhotoRenderer: PhotoRenderer {
    let renderer: any PhotoRenderer
    let willRender: @Sendable () async throws -> Void

    func render(
        image: CGImage,
        orientation: CGImagePropertyOrientation,
        scale: CGFloat,
        redactions: [Redaction]
    ) async throws -> CGImage {
        try await willRender()
        return try await renderer.render(image: image, orientation: orientation, scale: scale, redactions: redactions)
    }

    func render(imageSource: CGImageSource, redactions: [Redaction]) async throws -> CGImage {
        throw PhotoRenderError.noCGImage
    }
}
#endif
