//  Created by Geoff Pado on 11/27/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// A brush image from an asset catalog, used as an alpha mask when tinting brush images.
struct BrushMask {
    let image: CGImage

    /// The image's size in points.
    let size: CGSize

    /// - Parameter scale: The scale that the image will be drawn at, which picks between its 1x, 2x and 3x versions.
    init?(named name: String, in bundle: Bundle, scale: CGFloat) {
        #if canImport(UIKit)
        guard let image = UIImage(named: name, in: bundle, compatibleWith: UITraitCollection(displayScale: scale)),
              let cgImage = image.cgImage
        else { return nil }

        self.image = cgImage
        self.size = image.size
        #elseif canImport(AppKit)
        guard let image = bundle.image(forResource: name) else { return nil }

        var proposedRect = CGRect(origin: .zero, size: image.size)
        let transform = NSAffineTransform()
        transform.scale(by: scale)
        guard let cgImage = image.cgImage(forProposedRect: &proposedRect, context: nil, hints: [.ctm: transform])
        else { return nil }

        self.image = cgImage
        self.size = image.size
        #endif
    }

    /// The main screen's scale.
    static var defaultScale: CGFloat {
        #if canImport(UIKit)
        UIGraphicsImageRendererFormat.default().scale
        #elseif canImport(AppKit)
        NSScreen.main?.backingScaleFactor ?? 1
        #endif
    }
}
