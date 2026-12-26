//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics
import UniformTypeIdentifiers

extension CGImage {
    /// The type of the file that the image was read from, or `nil` if it was drawn.
    var imageType: UTType? {
        utType.flatMap { UTType($0 as String) }
    }
}
