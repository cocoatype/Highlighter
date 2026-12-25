//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

import DesignSystem
import EditingEngine
import Geometry
import Observations

/// Shows the document's image, scaled to fit, with the overlay for its text on top.
final class EditorCanvasView: NSView, EditingCanvas {
    let imageView = NSImageView()
    let textOverlayView = TextOverlayView()

    /// - Parameter imageSize: The image's size in pixels, which is the space that observations are in.
    init(image: NSImage?, imageSize: CGSize) {
        self.imageSize = imageSize
        super.init(frame: .zero)

        imageView.image = image
        imageView.imageScaling = .scaleProportionallyUpOrDown

        addSubview(imageView)
        addSubview(textOverlayView)
    }

    override func layout() {
        super.layout()
        imageView.frame = bounds

        guard imageSize.width > 0, imageSize.height > 0, bounds.width > 0, bounds.height > 0 else { return }
        textOverlayView.frame = CGRect(origin: .zero, size: imageSize).fitting(rect: bounds)
        // the overlay always draws in image coordinates, and AppKit scales them to its frame
        textOverlayView.setBoundsSize(imageSize)
    }

    // MARK: Text Observations

    var textObservations: [TextRectangleObservation]? {
        didSet { observationsDidChange() }
    }

    var recognizedTextObservations: [RecognizedTextObservation]? {
        didSet { observationsDidChange() }
    }

    var redactableCharacterObservations: [CharacterObservation] {
        redactableObservationUpdater.redactableCharacterObservations
    }

    func redactableCharacterObservationsUpdated() async {
        await redactableObservationUpdater.waitForUpdates()
    }

    private func observationsDidChange() {
        let detectedCharacterObservations = textObservations?.flatMap(\.characterObservations) ?? []
        let recognizedCharacterObservations = recognizedTextObservations?.flatMap(\.characterObservations) ?? []

        redactableObservationUpdater.update(
            detectedCharacterObservations: detectedCharacterObservations,
            recognizedCharacterObservations: recognizedCharacterObservations
        )

        overlayTask?.cancel()
        guard textObservations != nil, recognizedTextObservations != nil else { return }
        overlayTask = Task { [weak self, previewRedactionGenerator] in
            let redactions = await previewRedactionGenerator.fullTextRedactions(
                detectedCharacterObservations: detectedCharacterObservations,
                recognizedCharacterObservations: recognizedCharacterObservations
            )

            guard Task.isCancelled == false, redactions.isEmpty == false else { return }
            self?.textOverlayView.redactions = redactions
            self?.textOverlayView.flash()
        }
    }

    private let previewRedactionGenerator = PreviewRedactionGenerator(rgb: RGB(hex: 0x000000))
    private let redactableObservationUpdater = RedactableObservationUpdater()
    private(set) var overlayTask: Task<Void, Never>?

    // MARK: Redacting

    // The canvas can't show redactions until #613, and auto-redactions are applied in #655.
    func redact(_ observations: [any TextObservation], joinSiblings: Bool) {}
    func unredact(_ observation: any TextObservation) {}

    // MARK: Boilerplate

    private let imageSize: CGSize

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
#endif
