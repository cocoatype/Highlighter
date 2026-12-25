//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if !canImport(UIKit)
import CoreGraphics
import Foundation

import FactoryKit

import ErrorHandling

/// Reads the archive format of `UIBezierPath`, which AppKit doesn't have.
final class ArchivedBezierPath: NSObject, NSSecureCoding {
    let path: RedactionPath

    init?(coder: NSCoder) {
        let lineWidth = coder.decodeDouble(forKey: "UIBezierPathLineWidthKey")
        let miterLimit = coder.decodeDouble(forKey: "UIBezierPathMiterLimitKey")
        let flatness = coder.decodeDouble(forKey: "UIBezierPathFlatnessKey")

        // `init(rawValue:)` accepts any value for these C enums, so check the range first
        let lineCap = coder.decodeInt32(forKey: "UIBezierPathLineCapStyleKey")
        let lineJoin = coder.decodeInt32(forKey: "UIBezierPathLineJoinStyleKey")
        guard (CGLineCap.butt.rawValue...CGLineCap.square.rawValue).contains(lineCap),
              (CGLineJoin.miter.rawValue...CGLineJoin.bevel.rawValue).contains(lineJoin)
        else { return nil }

        guard let pathData = coder.decodeObject(of: NSData.self, forKey: "UIBezierPathCGPathDataKey"),
              let elements = ArchivedPathElements(data: pathData as Data)?.elements,
              let lineCapStyle = CGLineCap(rawValue: lineCap),
              let lineJoinStyle = CGLineJoin(rawValue: lineJoin),
              lineWidth.isFinite, lineWidth >= 0, miterLimit.isFinite, flatness.isFinite
        else { return nil }

        path = RedactionPath(
            elements: elements,
            lineWidth: lineWidth,
            lineCapStyle: lineCapStyle,
            lineJoinStyle: lineJoinStyle,
            miterLimit: miterLimit,
            flatness: flatness,
            usesEvenOddFillRule: coder.decodeBool(forKey: "UIBezierPathUsesEvenOddFillRuleKey"),
        )
    }

    static var supportsSecureCoding: Bool { true }

    func encode(with coder: NSCoder) {
        Container.shared.errorHandler().notImplemented()
    }
}
#endif
