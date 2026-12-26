//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Photos
import UIKit

import Exporting
import Redactions
import Rendering

public extension ExportingPreparer {
    init(image: UIImage, asset: PHAsset?, redactions: [Redaction]) throws {
        guard let cgImage = image.cgImage else { throw PhotoRenderError.noCGImage }

        self.init(
            image: cgImage,
            orientation: image.imageOrientation.cgImageOrientation,
            scale: image.scale,
            asset: asset,
            redactions: redactions
        )
    }
}
