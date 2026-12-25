//  Created by Geoff Pado on 10/31/24.
//  Copyright © 2024 Cocoatype, LLC. All rights reserved.

import UIKit

import DesignSystem
import EditingEngine
import Tools

class PhotoEditingPathBrushStrokeView: UIControl {
    init() {
        super.init(frame: .zero)
        backgroundColor = .clear
        isOpaque = false
        translatesAutoresizingMaskIntoConstraints = false
    }

    var color = UIColor.black {
        didSet { updatePathLayer() }
    }

    var zoomScale: CGFloat = 1.0 {
        didSet { updatePathLayer() }
    }

    var tool: HighlighterTool = .magic {
        didSet { updatePathLayer() }
    }

    override class var layerClass: AnyClass { PathLayer.self }
    private var pathLayer: PathLayer? { layer as? PathLayer }

    private func updatePathLayer() {
        let style = ToolLineStyle(tool: tool, zoomScale: zoomScale)
        pathLayer?.lineWidth = style.lineWidth
        pathLayer?.lineDashPattern = style.dashPattern?.map { NSNumber(value: $0) }
        pathLayer?.strokeColor = switch tool {
        case .magic, .manual, .lasso: color.cgColor
        case .eraser: UIColor.primaryExtraLight.withAlphaComponent(0.6).cgColor
        }
    }

    // superCoolDefinitelyAwesomeUI by @KaenAitch on 2025-02-07
    // the path for displaying on the preview layer
    private var superCoolDefinitelyAwesomeUI: CGPath? {
        stroke?.displayPath(for: tool)
    }

    // MARK: Touch Handling

    private var stroke: StrokePath?

    /// The stroke being drawn, with the drawing properties that redactions made from it are saved with.
    var currentPath: UIBezierPath? {
        guard let stroke else { return nil }

        let path = UIBezierPath(cgPath: stroke.cgPath)
        path.lineCapStyle = .butt
        path.lineJoinStyle = .bevel
        path.lineWidth = stroke.lineWidth
        path.usesEvenOddFillRule = true
        return path
    }

    private func clearPath() {
        stroke = nil
        pathLayer?.path = nil
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesBegan(touches, with: event)
        guard let touch = touches.first else { return }

        stroke = StrokePath(startingAt: touch.location(in: self), zoomScale: zoomScale)
        pathLayer?.path = superCoolDefinitelyAwesomeUI
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesMoved(touches, with: event)
        guard let touch = touches.first, let stroke else { return }

        stroke.move(to: touch.location(in: self))

        // Update shape layer with the new path
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        pathLayer?.path = superCoolDefinitelyAwesomeUI
        CATransaction.commit()
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesCancelled(touches, with: event)
        clearPath()
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        super.touchesEnded(touches, with: event)
        guard let touch = touches.first, let stroke else { return }

        stroke.end(at: touch.location(in: self))
        pathLayer?.path = superCoolDefinitelyAwesomeUI

        sendActions(for: .touchUpInside)
        clearPath()
    }

    // MARK: Boilerplate

    @available(*, unavailable)
    required init(coder: NSCoder) {
        let typeName = NSStringFromClass(type(of: self))
        fatalError("\(typeName) does not implement init(coder:)")
    }

    private class PathLayer: CAShapeLayer {
        override init() {
            super.init()
            fillColor = nil
            strokeColor = UIColor.black.cgColor
            lineCap = .butt
            lineJoin = .bevel
            lineWidth = ToolLineStyle(tool: .magic, zoomScale: 1).lineWidth
            fillRule = .evenOdd
        }

        override init(layer: Any) {
            super.init(layer: layer)
        }

        @available(*, unavailable)
        required init(coder: NSCoder) {
            let typeName = NSStringFromClass(type(of: self))
            fatalError("\(typeName) does not implement init(coder:)")
        }
    }
}
