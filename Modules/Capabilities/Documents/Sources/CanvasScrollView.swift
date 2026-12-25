//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

import EditingEngine
import Geometry

/// Scrolls and zooms the canvas.
///
/// The canvas is always the same size, about one point for each of the image's pixels, and magnification scales everything in
/// it together. It can't be zoomed out further than fitting in the window. It starts out that way, and stays fitted as the
/// window resizes until it's zoomed in.
final class CanvasScrollView: NSScrollView {
    init(canvasView: NSView, canvasSize: CGSize) {
        super.init(frame: .zero)

        contentView = CenteringClipView()
        drawsBackground = false
        hasHorizontalScroller = true
        hasVerticalScroller = true
        autohidesScrollers = true
        allowsMagnification = true

        canvasView.frame = CGRect(origin: .zero, size: canvasSize)
        documentView = canvasView
    }

    /// The size for a canvas that shows an image without scaling down its pixels, in the shape it's displayed in. That's a
    /// different shape than its pixels if its horizontal and vertical resolutions are different.
    static func canvasSize(imageSize: CGSize, pixelSize: CGSize) -> CGSize {
        guard imageSize.width > 0, imageSize.height > 0 else { return pixelSize }
        let scale = max(pixelSize.width / imageSize.width, pixelSize.height / imageSize.height)
        return CGSize(width: imageSize.width * scale, height: imageSize.height * scale)
    }

    // MARK: Zooming

    var canZoomIn: Bool { magnification < maxMagnification && ZoomStops.stop(above: magnification) != nil }
    var canZoomOut: Bool { isZoomedToFit == false }

    func zoomIn() {
        guard canZoomIn, let stop = ZoomStops.stop(above: magnification) else { return }
        magnification = min(stop, maxMagnification)
    }

    func zoomOut() {
        guard canZoomOut else { return }
        magnification = max(ZoomStops.stop(below: magnification) ?? minMagnification, minMagnification)
    }

    func zoomToFit() {
        magnification = minMagnification
    }

    private var isZoomedToFit: Bool { magnification <= minMagnification }

    // MARK: Layout

    override func layout() {
        super.layout()
        updateMagnificationLimits()
    }

    private func updateMagnificationLimits() {
        guard let canvasSize = documentView?.frame.size, canvasSize.width > 0, canvasSize.height > 0,
              bounds.width > 0, bounds.height > 0
        else { return }

        let fittedMagnification = CGRect(origin: .zero, size: canvasSize).fitting(rect: bounds).width / canvasSize.width
        guard fittedMagnification != minMagnification || hasBeenFitted == false else { return }

        let shouldFit = isZoomedToFit || hasBeenFitted == false
        hasBeenFitted = true
        minMagnification = fittedMagnification
        maxMagnification = max(fittedMagnification, ZoomStops.all.last ?? fittedMagnification)
        if shouldFit || magnification < fittedMagnification {
            magnification = fittedMagnification
        }
    }

    // MARK: Boilerplate

    private var hasBeenFitted = false

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
#endif
