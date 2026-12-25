//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import Vision

import protocol Observations.VisionText

/// Puts every range of its string in the same box.
struct StubVisionText: VisionText {
    let string: String
    let boundingBox: CGRect

    func boundingBox(for range: Range<String.Index>) throws -> VNRectangleObservation? {
        VNRectangleObservation(boundingBox: boundingBox)
    }
}
#endif
