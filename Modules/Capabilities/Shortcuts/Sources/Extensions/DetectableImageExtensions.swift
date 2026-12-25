//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Foundation
import ImageIO

import Detections
import Rendering

extension DetectableImage {
    /// Creates a detectable image from the same image in the file that `PhotoRenderer` draws the redactions on, or
    /// `nil` if the data isn't an image.
    init?(data: Data) {
        guard let imageSource = CGImageSource.create(data),
              let image = imageSource.image
        else { return nil }

        self.init(cgImage: image, orientation: imageSource.imageOrientation ?? .up)
    }
}
