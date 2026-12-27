//  Created by Geoff Pado on 6/23/25.
//  Copyright © 2025 Cocoatype, LLC. All rights reserved.

import CoreGraphics
import Vision

import struct Observations.TextRectangleObservation

extension TextRectangleObservation {
    init(_ string: String) {
        self.init(
            VNTextObservation(boundingBox: .zero),
            scaledTo: CGSize(width: 20, height: 20)
        )
    }
}
