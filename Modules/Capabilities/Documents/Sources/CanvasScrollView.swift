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
/// window resizes until it's zoomed in. The exception is a tiny image, which stops growing at the last of the `ZoomStops`.
final class CanvasScrollView: NSScrollView {
    init(canvasView: NSView, canvasSize: CGSize) {
        super.init(frame: .zero)

        contentView = CenteringClipView()
        drawsBackground = false
        autohidesScrollers = true
        allowsMagnification = true
        maxMagnification = ZoomStops.all.last ?? maxMagnification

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

    var canZoomIn: Bool { hasBeenFitted && ZoomStops.stop(above: magnification) != nil }

    /// Whether the canvas is zoomed in further than fitting in the window.
    var canZoomOut: Bool { hasBeenFitted && magnification > minMagnification }

    func zoomIn() {
        guard canZoomIn, let stop = ZoomStops.stop(above: magnification) else { return }
        magnification = stop
    }

    func zoomOut() {
        guard canZoomOut else { return }
        magnification = max(ZoomStops.stop(below: magnification) ?? minMagnification, minMagnification)
    }

    func zoomToFit() {
        guard canZoomOut else { return }
        magnification = minMagnification
    }

    // MARK: Layout

    /// Whether the canvas has ever been scaled to fit. It can't be until it and the scroll view have a size.
    private var hasBeenFitted = false

    override func layout() {
        super.layout()
        updateFittedMagnification()
    }

    // This is called whenever the canvas scrolls or zooms. Rounding can make a fitted canvas slightly larger than the
    // scroll view, which would show scrollers that take up space, so only have them while they're needed.
    override func reflectScrolledClipView(_ clipView: NSClipView) {
        if hasVerticalScroller != canZoomOut {
            hasHorizontalScroller = canZoomOut
            hasVerticalScroller = canZoomOut
        }
        super.reflectScrolledClipView(clipView)
    }

    private func updateFittedMagnification() {
        guard let canvasSize = documentView?.frame.size, canvasSize.width > 0, canvasSize.height > 0,
              bounds.width > 0, bounds.height > 0
        else { return }

        let fittedScale = CGRect(origin: .zero, size: canvasSize).fitting(rect: bounds).width / canvasSize.width
        // the minimum can't be larger than the maximum
        let fittedMagnification = min(fittedScale, maxMagnification)
        guard fittedMagnification != minMagnification || hasBeenFitted == false else { return }

        let shouldFit = canZoomOut == false
        hasBeenFitted = true
        minMagnification = fittedMagnification
        if shouldFit || magnification < fittedMagnification {
            magnification = fittedMagnification
        }
    }

    // MARK: Boilerplate

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
#endif
