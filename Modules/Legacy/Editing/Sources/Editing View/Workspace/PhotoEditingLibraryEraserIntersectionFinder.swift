//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

private import ClippingBezier
import CoreGraphics

import EditingEngine

/// Finds whether an eraser stroke touches part of a redaction.
struct PhotoEditingLibraryEraserIntersectionFinder: IntersectionFinder {
    func intersectionExists(between lhs: CGPath, and rhs: CGPath) -> Bool {
        UIBezierPath(cgPath: lhs).intersection(with: UIBezierPath(cgPath: rhs))?.count ?? 0 > 0
    }
}
