//  Created by Geoff Pado on 11/14/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import FactoryKit

import Detections
import ErrorHandling

/// Detects and recognizes text in the editing image, hands the results to
/// the editing canvas, and applies auto-redactions once text is recognized.
@MainActor
public final class TextDetectionController {
    public init(canvas: any EditingCanvas, autoRedactor: AutoRedactor) {
        self.canvas = canvas
        self.autoRedactor = autoRedactor
    }

    /// Starts detecting text in the image, canceling any detection in progress.
    public func detectText(in image: DetectableImage) {
        cancelDetection()
        detectionTask = Task { [weak self] in
            await self?.detectTextAndAutoRedact(in: image)
        }
    }

    /// Cancels any detection in progress, so its results are ignored.
    public func cancelDetection() {
        detectionTask?.cancel()
    }

    /// Runs text detection and recognition, then applies auto-redactions
    /// once the redactable observations have been calculated from both.
    func detectTextAndAutoRedact(in image: DetectableImage) async {
        async let detection: Void = detectTextRectangles(in: image)
        async let recognition = recognizeText(in: image)
        let (_, didRecognizeText) = await (detection, recognition)

        guard didRecognizeText, Task.isCancelled == false else { return }
        await canvas.redactableCharacterObservationsUpdated()

        guard Task.isCancelled == false else { return }
        autoRedactor.autoRedact()
    }

    private func detectTextRectangles(in image: DetectableImage) async {
        do {
            let textObservations = try await textDetector.detectText(in: image)
            guard Task.isCancelled == false else { return }
            canvas.textObservations = textObservations
        } catch { errorHandler.log(error, module: "Editing", type: "PhotoEditingViewController") }
    }

    /// Returns whether text was recognized.
    private func recognizeText(in image: DetectableImage) async -> Bool {
        do {
            let recognizedTextObservations = try await textDetector.recognizeText(in: image)
            guard Task.isCancelled == false else { return false }
            canvas.recognizedTextObservations = recognizedTextObservations
            return true
        } catch {
            errorHandler.log(error, module: "Editing", type: "PhotoEditingViewController")
            return false
        }
    }

    // MARK: Boilerplate

    @Injected(\.errorHandler) private var errorHandler
    @Injected(\.textDetector) private var textDetector
    private var detectionTask: Task<Void, Never>?
    private let canvas: any EditingCanvas
    private let autoRedactor: AutoRedactor
}
