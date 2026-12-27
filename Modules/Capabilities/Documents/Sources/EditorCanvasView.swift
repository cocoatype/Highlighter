//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

import FactoryKit

import DesignSystem
import EditingEngine
import Geometry
import Logging
import Observations
import Tools

/// Shows the document's image, scaled to fit, with the overlay for its text and its redactions on top.
final class EditorCanvasView: NSView, EditingCanvas, SeekCanvas {
    let imageView = NSImageView()
    let imageSpaceView: ImageSpaceView
    let textOverlayView = TextOverlayView()
    let seekOverlayView = TextOverlayView()
    let wordAccessibilityView: WordAccessibilityView
    let strokeView = StrokeView()

    /// - Parameter pixelSize: The image's size in pixels, which is the space that observations are in.
    init(image: NSImage?, pixelSize: CGSize, redactionList: RedactionList) {
        imageSpaceView = ImageSpaceView(pixelSize: pixelSize)
        self.redactionList = redactionList
        wordAccessibilityView = WordAccessibilityView(redactionList: redactionList)
        super.init(frame: .zero)

        imageView.image = image
        imageView.imageScaling = .scaleProportionallyUpOrDown
        // the words in the image are described instead
        imageView.cell?.setAccessibilityElement(false)

        addSubview(imageView)
        addSubview(imageSpaceView)
        imageSpaceView.addOverlay(textOverlayView)
        imageSpaceView.addOverlay(seekOverlayView)
        imageSpaceView.addOverlay(RedactionsView(redactionList: redactionList))
        imageSpaceView.addOverlay(wordAccessibilityView)
        wordAccessibilityView.onActivate = { [weak self] in self?.activate($0, $1) }
        // this needs to be in front to get the mouse events, so it passes VoiceOver on to the words underneath
        strokeView.wordAccessibilityView = wordAccessibilityView
        imageSpaceView.addOverlay(strokeView)
        strokeView.onStroke = { [weak self] in self?.strokeDidEnd($0) }
    }

    // MARK: Tools

    /// What drags do.
    var highlighterTool = HighlighterTool.magic {
        didSet {
            strokeView.highlighterTool = highlighterTool

            if highlighterTool != oldValue {
                previousHighlighterTool = oldValue
            }

            if highlighterTool == .magic {
                flashTextOverlay()
            }

            onHighlighterToolChange?()
        }
    }

    private var previousHighlighterTool = HighlighterTool.magic

    /// Switches to the eraser, or from the eraser back to the tool before it.
    func toggleEraser() {
        highlighterTool = highlighterTool == .eraser ? previousHighlighterTool : .eraser
    }

    var onHighlighterToolChange: (() -> Void)?

    /// The color of new redactions.
    var color = RGB(hex: 0x000000) {
        didSet { strokeView.strokeColor = NSColor(color) }
    }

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
        didSet {
            observationsDidChange()
            wordAccessibilityView.words = recognizedTextObservations?.flatMap(\.allWordObservations).map(AccessibleWord.init) ?? []
        }
    }

    var redactableCharacterObservations: [CharacterObservation] {
        redactableObservationUpdater.redactableCharacterObservations
    }

    func redactableCharacterObservationsUpdated() async {
        await redactableObservationUpdater.waitForUpdates()
    }

    private func observationsDidChange() {
        redactableObservationUpdater.update(
            detectedCharacterObservations: textObservations?.flatMap(\.characterObservations) ?? [],
            recognizedCharacterObservations: recognizedTextObservations?.flatMap(\.characterObservations) ?? []
        )

        flashTextOverlay()
    }

    /// Briefly highlights the text that can be redacted, once text has been detected and recognized.
    private func flashTextOverlay() {
        overlayTask?.cancel()
        guard let textObservations, let recognizedTextObservations else { return }
        let previewRedactionGenerator = PreviewRedactionGenerator(rgb: color)
        let detectedCharacterObservations = textObservations.flatMap(\.characterObservations)
        let recognizedCharacterObservations = recognizedTextObservations.flatMap(\.characterObservations)

        overlayTask = Task { [weak self] in
            let redactions = await previewRedactionGenerator.fullTextRedactions(
                detectedCharacterObservations: detectedCharacterObservations,
                recognizedCharacterObservations: recognizedCharacterObservations
            )

            guard Task.isCancelled == false, redactions.isEmpty == false else { return }
            self?.textOverlayView.redactions = redactions
            self?.textOverlayView.flash()
        }
    }

    private let redactableObservationUpdater = RedactableObservationUpdater()
    private(set) var overlayTask: Task<Void, Never>?

    // MARK: Boilerplate

    @Injected(\.logger) var logger
    let redactionList: RedactionList

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
#endif
