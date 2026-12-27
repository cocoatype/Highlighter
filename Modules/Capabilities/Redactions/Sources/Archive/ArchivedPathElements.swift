//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if !canImport(UIKit)
import CoreGraphics
import Foundation

/// Reads the path geometry in an archived `UIBezierPath`: for each element, its type and point count as 32-bit
/// integers, then its points as pairs of 32-bit floats, all little-endian.
struct ArchivedPathElements {
    let elements: [RedactionPath.Element]

    /// Returns `nil` if the data is malformed.
    init?(data: Data) {
        var remainingData = data[...]

        func nextInteger() -> UInt32? {
            guard remainingData.count >= 4 else { return nil }
            defer { remainingData = remainingData.dropFirst(4) }
            return remainingData.prefix(4).reversed().reduce(0) { $0 << 8 | UInt32($1) }
        }

        func nextPoint() -> CGPoint? {
            guard let x = nextInteger().map(Float.init(bitPattern:)), x.isFinite,
                  let y = nextInteger().map(Float.init(bitPattern:)), y.isFinite
            else { return nil }
            return CGPoint(x: CGFloat(x), y: CGFloat(y))
        }

        var elements = [RedactionPath.Element]()
        while remainingData.isEmpty == false {
            guard let type = nextInteger().flatMap({ CGPathElementType(rawValue: Int32(bitPattern: $0)) }),
                  let pointCount = nextInteger()
            else { return nil }

            switch (type, pointCount) {
            case (.moveToPoint, 1):
                guard let point = nextPoint() else { return nil }
                elements.append(.move(to: point))
            case (.addLineToPoint, 1):
                guard let point = nextPoint() else { return nil }
                elements.append(.line(to: point))
            case (.addQuadCurveToPoint, 2):
                guard let control = nextPoint(), let point = nextPoint() else { return nil }
                elements.append(.quadCurve(to: point, control: control))
            case (.addCurveToPoint, 3):
                guard let control1 = nextPoint(), let control2 = nextPoint(), let point = nextPoint() else { return nil }
                elements.append(.curve(to: point, control1: control1, control2: control2))
            case (.closeSubpath, 0):
                elements.append(.closeSubpath)
            default:
                return nil
            }
        }

        // Core Graphics can't add to a path that has no current point.
        if let first = elements.first {
            guard case .move = first else { return nil }
        }

        self.elements = elements
    }
}
#endif
