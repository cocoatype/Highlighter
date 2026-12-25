//  Created by Geoff Pado on 5/8/24.
//  Copyright © 2024 Cocoatype, LLC. All rights reserved.

import CoreGraphics

import Geometry

extension CGPath {
    var shape: Shape? {
        var points = [CGPoint]()
        applyWithBlock { element in
            switch element.pointee.type {
            case .moveToPoint, .addLineToPoint:
                points.append(element.pointee.points[0])
            case .addQuadCurveToPoint, .addCurveToPoint, .closeSubpath:
                break
            @unknown default:
                break
            }
        }

        // brush strokes have fewer than four points; they stay paths
        guard points.count >= 4 else { return nil }

        return Shape(
            bottomLeft: points[1],
            bottomRight: points[2],
            topLeft: points[0],
            topRight: points[3]
        )
    }
}
