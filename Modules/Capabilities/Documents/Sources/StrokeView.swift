//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

import DesignSystem
import EditingEngine
import Redactions
import Tools

/// Follows drags with the mouse or trackpad, and shows the stroke while it's being drawn.
///
/// The view's bounds need to be the size of the image in pixels, so that strokes are in image coordinates.
final class StrokeView: NSView {
    /// Called with each finished stroke.
    var onStroke: ((RedactionPath) -> Void)?

    var highlighterTool = HighlighterTool.magic
    var strokeColor = NSColor.black

    init() {
        super.init(frame: .zero)
        wantsLayer = true
        clipsToBounds = true

        strokeLayer.fillColor = nil
        strokeLayer.lineCap = .butt
        strokeLayer.lineJoin = .bevel
        layer?.addSublayer(strokeLayer)
    }

    override var isFlipped: Bool { true }

    // MARK: Accessibility

    /// The view that describes the image to VoiceOver, which only asks the frontmost view what's at a point.
    weak var wordAccessibilityView: WordAccessibilityView?

    override func accessibilityHitTest(_ point: NSPoint) -> Any? {
        wordAccessibilityView?.accessibilityHitTest(point)
    }

    // MARK: Mouse Handling

    override func mouseDown(with event: NSEvent) {
        // the number of points in the window that each pixel of the image takes up
        let zoomScale = abs(convert(NSSize(width: 1, height: 1), to: nil).width)
        let style = ToolLineStyle(tool: highlighterTool, zoomScale: zoomScale)
        updateStrokeLayer {
            $0.lineWidth = style.lineWidth
            $0.lineDashPattern = style.dashPattern?.map { NSNumber(value: $0) }
            $0.strokeColor = switch highlighterTool {
            case .magic, .lasso, .manual: strokeColor.cgColor
            case .eraser: NSColor.primaryExtraLight.withAlphaComponent(0.6).cgColor
            }
        }

        stroke = StrokePath(startingAt: location(of: event), zoomScale: zoomScale)
    }

    override func mouseDragged(with event: NSEvent) {
        guard let stroke else { return }
        stroke.move(to: location(of: event))
        updateStrokeLayer { $0.path = stroke.displayPath(for: highlighterTool) }
    }

    override func mouseUp(with event: NSEvent) {
        guard let stroke else { return }
        stroke.end(at: location(of: event))
        self.stroke = nil
        updateStrokeLayer { $0.path = nil }

        onStroke?(RedactionPath(
            cgPath: stroke.cgPath,
            lineWidth: stroke.lineWidth,
            lineCapStyle: .butt,
            lineJoinStyle: .bevel,
            miterLimit: 10,
            flatness: 0.6,
            usesEvenOddFillRule: true
        ))
    }

    private func location(of event: NSEvent) -> CGPoint {
        convert(event.locationInWindow, from: nil)
    }

    /// Changes the stroke layer without animating the changes.
    private func updateStrokeLayer(_ update: (CAShapeLayer) -> Void) {
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        update(strokeLayer)
        CATransaction.commit()
    }

    // MARK: Boilerplate

    let strokeLayer = CAShapeLayer()
    private var stroke: StrokePath?

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
#endif
