//  Created by Geoff Pado on 12/21/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics

import Tools

/// The path of a stroke as it's being drawn, smoothed with quadratic curves.
public final class StrokePath {
    /// The width of the area the stroke covers, in the coordinate space of its points. This is the same for every
    /// tool; the width that the stroke is displayed with comes from `ToolLineStyle`.
    public let lineWidth: Double

    public init(startingAt point: CGPoint, zoomScale: Double) {
        lineWidth = ToolLineStyle.standardLineWidth(zoomScale: zoomScale)
        previousPoint = point
        path.move(to: point)
    }

    /// Continues the stroke towards a point. The stroke only goes as far as the midpoint between this point and the
    /// one before it, so that the next curve can start there.
    public func move(to point: CGPoint) {
        let midPoint = CGPoint(
            x: (previousPoint.x + point.x) / 2,
            y: (previousPoint.y + point.y) / 2
        )

        if hasMoved {
            path.addQuadCurve(to: midPoint, control: previousPoint)
        } else {
            path.addLine(to: midPoint)
        }

        hasMoved = true
        previousPoint = point
    }

    /// Finishes the stroke with a straight line to its last point.
    public func end(at point: CGPoint) {
        path.addLine(to: point)
    }

    /// A copy of the stroke's current path.
    public var cgPath: CGPath {
        path.copy() ?? path
    }

    /// A copy of the path to show while drawing with a tool. The lasso's path is closed, to show the area it selects.
    public func displayPath(for tool: HighlighterTool) -> CGPath {
        guard case .lasso = tool, let closedPath = path.mutableCopy() else { return cgPath }

        closedPath.closeSubpath()
        return closedPath
    }

    private let path = CGMutablePath()
    private var previousPoint: CGPoint
    private var hasMoved = false
}
