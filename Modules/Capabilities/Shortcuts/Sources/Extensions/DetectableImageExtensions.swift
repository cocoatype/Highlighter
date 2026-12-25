//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Foundation
import ImageIO

import Detections

extension DetectableImage {
    /// Creates a detectable image from an image file's data, or `nil` if it isn't an image.
    ///
    /// Reads the first image in the file, because that's the one `PhotoRenderer` draws the redactions on.
    init?(data: Data) {
        guard let imageSource = CGImageSource.create(data),
              let image = CGImageSourceCreateImageAtIndex(imageSource, 0, nil)
        else { return nil }

        let properties = CGImageSourceCopyPropertiesAtIndex(imageSource, 0, nil) as? [String: Any]
        let orientation = (properties?[kCGImagePropertyOrientation as String] as? UInt32)
            .flatMap(CGImagePropertyOrientation.init(rawValue:))

        self.init(cgImage: image, orientation: orientation ?? .up)
    }
}
