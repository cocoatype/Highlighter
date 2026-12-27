//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics

/// The shapes of strokes to test. Each one ends where the renderer draws its last brush stamp.
enum TestStroke: String, CaseIterable, Sendable {
    case horizontal, vertical, angled, curved, corner, short, dot

    var cgPath: CGPath {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: 250, y: 130))
        switch self {
        case .horizontal:
            path.addLine(to: CGPoint(x: 350, y: 130))
        case .vertical:
            path.addLine(to: CGPoint(x: 250, y: 230))
        case .angled:
            path.addLine(to: CGPoint(x: 310, y: 210))
        case .curved:
            path.addQuadCurve(to: CGPoint(x: 350, y: 210), control: CGPoint(x: 350, y: 110))
            path.addLine(to: CGPoint(x: 350, y: 230))
        case .corner:
            path.addLine(to: CGPoint(x: 290, y: 190))
            path.addLine(to: CGPoint(x: 300, y: 130))
        case .short:
            path.addLine(to: CGPoint(x: 253, y: 134))
        case .dot:
            path.addLine(to: CGPoint(x: 250, y: 131))
        }
        return path
    }
}
