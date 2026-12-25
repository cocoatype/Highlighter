//  Created by Geoff Pado on 4/27/19.
//  Copyright © 2019 Cocoatype, LLC. All rights reserved.

import UIKit

import EditingEngine
import Geometry
import Observations
import Redactions
import Tools

class PhotoEditingScrollView: UIScrollView, EditingCanvas, SeekCanvas {
    init() {
        workspaceView = PhotoEditingWorkspaceView()
        super.init(frame: .zero)

        // Safe area insets are applied manually in `updateScrollViewContentInsets`
        // so the image is centered within the safe area at its default zoom.
        contentInsetAdjustmentBehavior = .never

        backgroundColor = .appBackground
        delegate = scrollViewDelegate
        showsHorizontalScrollIndicator = false
        showsVerticalScrollIndicator = false

        addSubview(workspaceView)

        panGestureRecognizer.minimumNumberOfTouches = 2

        NSLayoutConstraint.activate([
            workspaceView.centerXAnchor.constraint(equalTo: contentLayoutGuide.centerXAnchor),
            workspaceView.centerYAnchor.constraint(equalTo: contentLayoutGuide.centerYAnchor),
            workspaceView.widthAnchor.constraint(equalTo: contentLayoutGuide.widthAnchor),
            workspaceView.heightAnchor.constraint(equalTo: contentLayoutGuide.heightAnchor),
        ])
    }

    private(set) var workspaceView: PhotoEditingWorkspaceView

    public var color: UIColor {
        get { return workspaceView.color }
        set(newColor) { workspaceView.color = newColor }
    }

    var image: UIImage? {
        get { return workspaceView.image }
        set(newImage) {
            workspaceView.image = newImage
            updateZoomScale()
        }
    }

    var textObservations: [TextRectangleObservation]? {
        get { return workspaceView.textObservations }
        set(newTextObservations) {
            workspaceView.textObservations = newTextObservations
        }
    }

    var recognizedTextObservations: [RecognizedTextObservation]? {
        get { return workspaceView.recognizedTextObservations }
        set(newTextObservations) {
            workspaceView.recognizedTextObservations = newTextObservations
            updateAccessibilityElements()
        }
    }

    var redactableCharacterObservations: [CharacterObservation] {
        workspaceView.redactableCharacterObservations
    }

    /// Waits until `redactableCharacterObservations` reflects the current
    /// text and recognized text observations.
    func redactableCharacterObservationsUpdated() async {
        await workspaceView.redactableCharacterObservationsUpdated()
    }

    var seekPreviewObservations: [CharacterObservation] {
        get { workspaceView.seekPreviewObservations }
        set(newTextObservations) {
            workspaceView.seekPreviewObservations = newTextObservations
        }
    }

    public var highlighterTool: HighlighterTool {
        get { return workspaceView.highlighterTool }
        set(newTool) {
            workspaceView.highlighterTool = newTool
        }
    }

    // MARK: Redaction

    public var redactions: [Redaction] {
        workspaceView.redactions
    }

    public func add(_ redactions: [Redaction]) {
        workspaceView.add(redactions)
    }

    func redact(_ observations: [any TextObservation], joinSiblings: Bool) {
        workspaceView.redact(observations, joinSiblings: joinSiblings)
        updateAccessibilityElements()
    }

    func unredact(_ observation: any TextObservation) {
        workspaceView.unredact(observation)
        updateAccessibilityElements()
    }

    // MARK: Accessibility

    private func updateAccessibilityElements() {
        let wordObservations = recognizedTextObservations?.flatMap(\.allWordObservations) ?? []
        let accessibilityElements = wordObservations.map { observation in
            WordObservationAccessibilityElement(observation, in: workspaceView) { [weak self] observation, activation -> Bool in
                switch activation {
                case .redact: self?.redact([observation], joinSiblings: true)
                case .unredact: self?.unredact(observation)
                }

                return true
            }
        }

        workspaceView.accessibilityElements = accessibilityElements
        workspaceView.accessibilityCustomRotors = [RedactedWordObservationRotor(accessibilityElements: accessibilityElements)]
    }

    // MARK: View Lifecycle

    override func layoutSubviews() {
        super.layoutSubviews()
        updateZoomScale()
    }

    override func safeAreaInsetsDidChange() {
        super.safeAreaInsetsDidChange()
        updateZoomScale()
    }

    // MARK: Scaling

    private var safeBounds: CGRect {
        bounds.inset(by: safeAreaInsets)
    }

    private var minimumZoomScaleForCurrentImage: CGFloat {
        let safeBounds = safeBounds
        guard let image = image, safeBounds.width > 0, safeBounds.height > 0 else { return 1.0 }
        let imageSize = image.size * image.scale
        let imageBounds = CGRect(origin: .zero, size: imageSize)
        let zoomedBounds = imageBounds.fitting(rect: safeBounds).integral

        return zoomedBounds.width / imageBounds.width
    }

    private func updateZoomScale() {
        let oldMinimumZoomScale = minimumZoomScale
        minimumZoomScale = minimumZoomScaleForCurrentImage

        if zoomScale == oldMinimumZoomScale {
            zoomScale = minimumZoomScaleForCurrentImage
        }

        updateScrollViewContentInsets()
    }

    private func updateScrollViewContentInsets() {
        guard let image = image else { return }
        let zoomedImageSize = image.size * image.scale * zoomScale
        let safeAreaInsets = safeAreaInsets
        let safeSize = safeBounds.size

        let widthPadding = max(safeSize.width - zoomedImageSize.width, 0) / 2
        let heightPadding = max(safeSize.height - zoomedImageSize.height, 0) / 2

        contentInset = UIEdgeInsets(
            top: safeAreaInsets.top + heightPadding,
            left: safeAreaInsets.left + widthPadding,
            bottom: safeAreaInsets.bottom + heightPadding,
            right: safeAreaInsets.right + widthPadding
        )
        delegate?.scrollViewDidZoom?(self)
    }

    override func traitCollectionDidChange(_ previousTraitCollection: UITraitCollection?) {
        super.traitCollectionDidChange(previousTraitCollection)
        updateZoomScale()
    }

    // MARK: Boilerplate

    private let scrollViewDelegate = PhotoEditingScrollViewDelegate()

    @available(*, unavailable)
    required init(coder: NSCoder) {
        let className = String(describing: type(of: self))
        fatalError("\(className) does not implement init(coder:)")
    }
}

extension UIResponder {
    var scrollView: UIScrollView? {
        if let scrollView = (self as? UIScrollView) {
            return scrollView
        }

        return next?.scrollView
    }
}
