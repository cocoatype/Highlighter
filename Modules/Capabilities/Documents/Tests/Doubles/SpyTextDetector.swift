//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import Detections
import struct Observations.RecognizedTextObservation
import struct Observations.TextRectangleObservation

/// Recognizes text until it's canceled, and records when that starts and when it's canceled.
final class SpyTextDetector: TextDetecting {
    let recognitionStarts: AsyncStream<Void>
    let recognitionCancellations: AsyncStream<Void>

    init() {
        (recognitionStarts, startsContinuation) = AsyncStream.makeStream()
        (recognitionCancellations, cancellationsContinuation) = AsyncStream.makeStream()
    }

    func recognizeText(in image: DetectableImage) async throws -> [RecognizedTextObservation] {
        startsContinuation.yield()
        while Task.isCancelled == false {
            try? await Task.sleep(nanoseconds: 1_000_000_000)
        }
        cancellationsContinuation.yield()
        return []
    }

    func detectText(in image: DetectableImage) async throws -> [TextRectangleObservation] {
        []
    }

    private let startsContinuation: AsyncStream<Void>.Continuation
    private let cancellationsContinuation: AsyncStream<Void>.Continuation
}
#endif
