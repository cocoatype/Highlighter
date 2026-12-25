//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import Foundation

import Detections
import struct Observations.RecognizedText
import struct Observations.RecognizedTextObservation
import struct Observations.TextRectangleObservation

/// Recognizes one line of text in the bottom left quarter of any image, and detects no text rectangles.
struct StubTextDetector: TextDetecting {
    func recognizeText(in image: DetectableImage) async throws -> [RecognizedTextObservation] {
        let visionText = StubVisionText(string: "text", boundingBox: CGRect(x: 0, y: 0, width: 0.5, height: 0.5))
        let observation = RecognizedTextObservation(
            RecognizedText(recognizedText: visionText, uuid: UUID()),
            imageSize: CGSize(width: image.cgImage.width, height: image.cgImage.height)
        )
        return [observation].compactMap { $0 }
    }

    func detectText(in image: DetectableImage) async throws -> [TextRectangleObservation] {
        []
    }
}
#endif
