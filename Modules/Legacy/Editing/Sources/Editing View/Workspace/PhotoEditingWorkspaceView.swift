//  Created by Geoff Pado on 4/17/19.
//  Copyright © 2019 Cocoatype, LLC. All rights reserved.

import UIKit

private import ClippingBezier
import FactoryKit

import EditingEngine
import Logging
import Observations
import Redactions
import Tools

class PhotoEditingWorkspaceView: UIControl, UIGestureRecognizerDelegate {
    @Injected(\.logger) private var logger
    init() {
        redactionView = PhotoEditingRedactionView(redactionList: redactionList)
        super.init(frame: .zero)
        redactionList.undoManagerProvider = { [weak self] in self?.undoManager }

        isAccessibilityElement = false
        backgroundColor = .appBackground
        translatesAutoresizingMaskIntoConstraints = false

        addSubview(imageView)
        addSubview(visualizationView)
        addSubview(debugView)
        addSubview(redactionView)
        addSubview(brushStrokeView)

        func constraints(for view: UIView) -> [NSLayoutConstraint] {
            [
                view.centerXAnchor.constraint(equalTo: centerXAnchor),
                view.centerYAnchor.constraint(equalTo: centerYAnchor),
                view.widthAnchor.constraint(equalTo: widthAnchor),
                view.heightAnchor.constraint(equalTo: heightAnchor),
            ]
        }

        NSLayoutConstraint.activate(
            constraints(for: imageView) +
            constraints(for: visualizationView) +
            constraints(for: debugView) +
            constraints(for: redactionView) +
            constraints(for: brushStrokeView)
        )

        brushStrokeView.addTarget(self, action: #selector(handleStrokeBegin), for: .touchDown)
        brushStrokeView.addTarget(self, action: #selector(handleStrokeCompletion), for: .touchUpInside)

        pencilDelegate.workspaceView = self
        addGestureRecognizer(switchControlGestureRecognizer)
        addInteraction(pencilDelegate.newPencilInteraction())

        if #available(iOS 17.5, *) {
            feedbackGenerator = UICanvasFeedbackGenerator(view: self)
        }
    }

    // whoDidThisOhIDidThis by @AdamWulf on 2024-07-25
    // the previously-selected highlighter tool
    var whoDidThisOhIDidThis = HighlighterTool.manual

    var highlighterTool = HighlighterTool.magic {
        didSet(oldValue) {
            brushStrokeView.tool = highlighterTool

            if oldValue != highlighterTool {
                whoDidThisOhIDidThis = oldValue
            }

            if highlighterTool == .magic {
                visualizationView.animateFullVisualization()
            }
        }
    }

    var color: UIColor = .black {
        didSet {
            brushStrokeView.color = color
            visualizationView.color = color
        }
    }

    var image: UIImage? {
        get { return imageView.image }
        set(newImage) {
            imageView.image = newImage
        }
    }

    var redactions: [Redaction] {
        return redactionList.redactions
    }

    func add(_ redactions: [Redaction]) {
        redactionList.add(redactions)
    }

    func redact(_ observations: [any TextObservation], joinSiblings: Bool) {
        if joinSiblings, let wordObservations = (observations as? [WordObservation]) {
            redactionList.add(Redaction(wordObservations, color: color))
        } else {
            observations.forEach { redact($0) }
        }
    }

    func redact<ObservationType: TextObservation>(_ textObservation: ObservationType) {
        redactionList.add(Redaction(textObservation, color: color))
    }

    func unredact<ObservationType: TextObservation>(_ textObservation: ObservationType) {
        redactionList.removeRedactions { existingRedaction in
            Redaction(textObservation, color: existingRedaction.color) == existingRedaction
        }
    }

    var textObservations: [TextRectangleObservation]? {
        get { return visualizationView.textObservations }
        set(newTextObservations) {
            visualizationView.textObservations = newTextObservations
            debugView.textObservations = newTextObservations
            updateRedactableObservations()
        }
    }

    var recognizedTextObservations: [RecognizedTextObservation]? {
        get { return visualizationView.recognizedTextObservations }
        set(newTextObservations) {
            visualizationView.recognizedTextObservations = newTextObservations
            debugView.recognizedTextObservations = newTextObservations
            updateRedactableObservations()
        }
    }

    private(set) var redactableCharacterObservations = [CharacterObservation]()

    /// Waits until `redactableCharacterObservations` reflects the current
    /// text and recognized text observations.
    func redactableCharacterObservationsUpdated() async {
        // a newer calculation may replace the one being awaited, so keep
        // waiting until the latest one has finished
        while let task = redactableObservationsTask {
            await task.value
            guard task != redactableObservationsTask else { return }
        }
    }

    private var redactableObservationsTask: Task<Void, Never>?
    private func updateRedactableObservations() {
        let recognizedCharacterObservations = recognizedTextObservations?.flatMap(\.characterObservations) ?? []
        let textCharacterObservations = textObservations?.flatMap(\.characterObservations) ?? []

        redactableObservationsTask?.cancel()
        redactableObservationsTask = Task { [weak self] in
            let calculator = ObservationCalculator(
                detectedCharacterObservations: textCharacterObservations,
                recognizedCharacterObservations: recognizedCharacterObservations
            )
            let filteredTextCharacterObservations = await calculator.calculatedObservations

            guard Task.isCancelled == false else { return }
            self?.redactableCharacterObservations = filteredTextCharacterObservations
        }
    }

    func scrollViewDidZoom(to zoomScale: CGFloat) {
        brushStrokeView.zoomScale = zoomScale
    }

    // MARK: Seek and Destroy

    var seekPreviewObservations: [CharacterObservation] {
        get { return visualizationView.seekPreviewObservations }
        set(newTextObservations) {
            visualizationView.seekPreviewObservations = newTextObservations
            if newTextObservations.count > 0 {
                visualizationView.presentPreviewVisualization()
            } else {
                visualizationView.hidePreviewVisualization()
            }
        }
    }

    // MARK: Actions

    private var feedbackGenerator: (any PhotoEditingWorkspaceFeedbackGenerator)?
    @objc func handleStrokeBegin() {
        feedbackGenerator?.prepare()
    }

    @objc func handleStrokeCompletion() {
        switch highlighterTool {
        case .magic: handleMagicStrokeCompletion()
        case .lasso: handleLassoCompletion()
        case .manual: handleManualStrokeCompletion()
        case .eraser: handleEraserCompletion()
        }

        logger.log(PhotoEditingWorkspaceViewTelemetryEventFactory().event(tool: highlighterTool, color: color))

        sendAction(#selector(PhotoEditingViewController.markHasMadeEdits), to: nil, for: nil)
    }

    private func handleMagicStrokeCompletion() {
        guard let strokePath = brushStrokeView.currentPath else { return }
        let strokeBorderPath = strokePath.strokeBorderPath
        let redactedCharacterObservations = redactableCharacterObservations
            .filter { strokeBorderPath.contains($0.bounds.center) }

        if let newRedaction = Redaction(redactedCharacterObservations, color: color) {
            redactionList.add(newRedaction)
            feedbackGenerator?.pathCompleted(at: newRedaction.paths.last?.currentPoint ?? bounds.center)
        }
    }

    private func handleLassoCompletion() {
        // brewpsyDaisy by @AdamWulf on 2024-12-04
        // the path to lasso
        guard let brewpsyDaisy = brushStrokeView.currentPath else { return }

        // swiftGodotGoGo by @CompileDev on 2025-01-31
        // the observations to redact
        let swiftGodotGoGo = redactableCharacterObservations
            .filter { brewpsyDaisy.contains($0.bounds.center) }

        // reloag by @mono_nz on 2025-01-31
        // the new redaction containing the lasso'd observations
        guard let reloag = Redaction(swiftGodotGoGo, color: color) else { return }
        redactionList.add(reloag)
        feedbackGenerator?.pathCompleted(at: reloag.paths.last?.currentPoint ?? bounds.center)
    }

    private func handleManualStrokeCompletion() {
        guard let strokePath = brushStrokeView.currentPath else { return }
        redactionList.add(Redaction(path: strokePath, color: color))
    }

    private func handleEraserCompletion() {
        guard let strokePath = brushStrokeView.currentPath else { return }
        let strokeBorderPath = strokePath.strokeBorderPath
        let intersectedRedactions = redactions.filter { redaction in
            redaction.paths.contains(where: { path in
                path.strokeBorderPath.intersection(with: strokeBorderPath)?.count ?? 0 > 0
            })
        }

        redactionList.remove(intersectedRedactions)
    }

    // MARK: Accessibility

    private lazy var switchControlGestureRecognizer: UITapGestureRecognizer = {
        let recognizer = UITapGestureRecognizer(target: self, action: #selector(handleSwitchTap))
        recognizer.delegate = self
        return recognizer
    }()

    override func gestureRecognizerShouldBegin(_ gestureRecognizer: UIGestureRecognizer) -> Bool {
        UIAccessibility.isSwitchControlRunning
    }

    @objc func handleSwitchTap() {
        guard UIAccessibility.isSwitchControlRunning else { return }
        let location = switchControlGestureRecognizer.location(in: self)
        let tappedElement = accessibilityElements?.first(where: { element in
            guard let accessibilityElement = element as? UIAccessibilityElement
            else { return false }

            return accessibilityElement.accessibilityFrameInContainerSpace.contains(location)
        }) as? UIAccessibilityElement

        tappedElement?.accessibilityActivate()
    }

    override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
        guard UIAccessibility.isSwitchControlRunning
        else { return super.hitTest(point, with: event) }

        return self
    }

    override func accessibilityActivate() -> Bool {
        return true
    }

    // MARK: Boilerplate

    private let imageView: PhotoEditingImageView = PhotoEditingImageView()
    private let visualizationView = PhotoEditingObservationVisualizationView()
    private let debugView = PhotoEditingObservationDebugView()
    private let redactionList = RedactionList()
    private let redactionView: PhotoEditingRedactionView
    private let brushStrokeView = PhotoEditingPathBrushStrokeView()
    private let pencilDelegate = PhotoEditingWorkspacePencilDelegate()

    @available(*, unavailable)
    required init(coder: NSCoder) {
        let className = String(describing: type(of: self))
        fatalError("\(className) does not implement init(coder:)")
    }
}
