//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

import DesignSystem
import EditingEngine
import Geometry
import Observations

/// Shows the document's image, scaled to fit, with the overlay for its text and its redactions on top.
final class EditorCanvasView: NSView, EditingCanvas, SeekCanvas {
    let imageView = NSImageView()
    let imageSpaceView: ImageSpaceView
    let textOverlayView = TextOverlayView()
    let seekOverlayView = TextOverlayView()

    /// - Parameter pixelSize: The image's size in pixels, which is the space that observations are in.
    init(image: NSImage?, pixelSize: CGSize, redactionList: RedactionList) {
        imageSpaceView = ImageSpaceView(pixelSize: pixelSize)
        self.redactionList = redactionList
        super.init(frame: .zero)

        imageView.image = image
        imageView.imageScaling = .scaleProportionallyUpOrDown

        addSubview(imageView)
        addSubview(imageSpaceView)
        imageSpaceView.addOverlay(textOverlayView)
        imageSpaceView.addOverlay(seekOverlayView)
        imageSpaceView.addOverlay(RedactionsView(redactionList: redactionList))
    }

    /// The color of new redactions.
    var color = RGB(hex: 0x000000)

    // MARK: Layout

    override func layout() {
        super.layout()
        imageView.frame = bounds

        // the image view fits the image's size in points, which has a different shape than its size in pixels if the
        // image's horizontal and vertical resolutions are different
        guard let imageSize = imageView.image?.size,
              imageSize.width > 0, imageSize.height > 0, bounds.width > 0, bounds.height > 0
        else { return }
        imageSpaceView.display(in: CGRect(origin: .zero, size: imageSize).fitting(rect: bounds))
    }

    // MARK: Find

    var seekPreviewObservations = [CharacterObservation]() {
        didSet {
            let generator = PreviewRedactionGenerator(rgb: color)
            seekOverlayView.redactions = generator.seekRedactions(for: seekPreviewObservations)
            seekOverlayView.alphaValue = seekPreviewObservations.isEmpty ? 0 : 0.4
        }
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

    // MARK: Boilerplate

    let redactionList: RedactionList

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
#endif
