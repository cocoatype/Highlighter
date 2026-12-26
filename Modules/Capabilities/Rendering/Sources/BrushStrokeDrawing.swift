//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics

import Brushes
import Geometry
import Redactions

/// Draws a manual stroke with the brush.
///
/// Brush stamps are translucent, and there can be gaps between them when the stroke is thin, so the stamps alone don't
/// always hide what's underneath. This fills the inside of the stroke first, which leaves only its edges to the stamps.
struct BrushStrokeDrawing {
    /// The area that this draws in.
    let bounds: CGRect

    init(path: RedactionPath, color: CGColor) throws {
        self.color = color
        stampImage = try BrushStampFactory.brushStamp(scaledToHeight: path.lineWidth, color: color)

        var stampPoints = [CGPoint]()
        path.cgPath.dashedPath.forEachPoint { stampPoints.append($0) }
        self.stampPoints = stampPoints

        let stampOffset = CGAffineTransform(translationX: stampImage.size.width * -0.5, y: stampImage.size.height * -0.5)
        bounds = path.cgPath.boundingBoxOfPath
            .insetBy(dx: stampImage.size.width * -0.5, dy: stampImage.size.height * -0.5)
        core = BrushStampFactory.brushStampCore(scaledToHeight: path.lineWidth).applying(stampOffset)
    }

    func draw(in context: CGContext) {
        context.setFillColor(color)
        for outline in coreOutlines {
            context.addLines(between: outline)
            // filling these all at once is very slow for long strokes
            context.fillPath()
        }

        for point in stampPoints {
            context.saveGState()
            context.translateBy(x: stampImage.size.width * -0.5, y: stampImage.size.height * -0.5)
            context.draw(stampImage, in: CGRect(origin: point, size: stampImage.size))
            context.restoreGState()
        }
    }

    /// The areas that the core of the brush passes over on its way from each stamp to the next.
    ///
    /// These follow the stamps rather than the stroke's path, so they can't go past the stamps at corners or at the ends.
    /// This assumes that the path is one continuous stroke, since a gap between subpaths would be filled too.
    private var coreOutlines: [[CGPoint]] {
        // the last stamp is repeated so that there's always something to fill, even if it's the only one
        zip(stampPoints, stampPoints.dropFirst() + stampPoints.suffix(1))
            .map { core.sweptOutline(from: $0, to: $1) }
    }

    private let color: CGColor
    private let core: CGRect
    private let stampImage: CGImage
    private let stampPoints: [CGPoint]
}
