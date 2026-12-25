//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics

import FactoryKit

import Redactions

/// Finds the redactions that an eraser stroke touches.
public struct EraserHitTester {
    @Injected(\.eraserIntersectionFinder) private var finder

    public init() {}

    /// The redactions with at least one part whose outline is touched by a stroke.
    ///
    /// Shapes are only touched at their edges, so a stroke that stays inside of a shape doesn't touch it.
    public func redactions(in redactions: [Redaction], touchedBy strokePath: RedactionPath) -> [Redaction] {
        let strokeBorderPath = strokePath.strokeBorderPath
        return redactions.filter { redaction in
            redaction.parts.contains { part in
                finder.intersectionExists(between: borderPath(for: part), and: strokeBorderPath)
            }
        }
    }

    private func borderPath(for part: RedactionPart) -> CGPath {
        switch part {
        case .path(let path):
            path.strokeBorderPath
        case .shape(let shape):
            // the default drawing properties of a `UIBezierPath`
            shape.path.copy(strokingWithWidth: 1, lineCap: .butt, lineJoin: .miter, miterLimit: 10)
        }
    }
}
