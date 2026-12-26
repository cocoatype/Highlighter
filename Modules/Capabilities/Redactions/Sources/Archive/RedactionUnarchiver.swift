//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Foundation

import DesignSystem

#if canImport(UIKit)
import UIKit
#endif

/// Decodes the `UIColor` and `UIBezierPath` archives in saved redactions.
enum RedactionUnarchiver {
    #if canImport(UIKit)
    static func rgb(from data: Data) throws -> RGB {
        try RGB(color: NSKeyedUnarchiver.unarchivedObject(ofClass: UIColor.self, from: data) ?? .black)
    }

    static func path(from data: Data) throws -> RedactionPath? {
        try NSKeyedUnarchiver.unarchivedObject(ofClass: UIBezierPath.self, from: data).map(RedactionPath.init)
    }
    #else
    static func rgb(from data: Data) throws -> RGB {
        try unarchivedObject(of: ArchivedColor.self, named: "UIColor", from: data).rgb
    }

    static func path(from data: Data) throws -> RedactionPath? {
        try unarchivedObject(of: ArchivedBezierPath.self, named: "UIBezierPath", from: data).path
    }

    private static func unarchivedObject<Archived: NSObject & NSSecureCoding>(
        of archivedClass: Archived.Type,
        named className: String,
        from data: Data
    ) throws -> Archived {
        let unarchiver = try NSKeyedUnarchiver(forReadingFrom: data)
        defer { unarchiver.finishDecoding() }
        unarchiver.requiresSecureCoding = true
        unarchiver.setClass(archivedClass, forClassName: className)

        guard let object = try unarchiver.decodeTopLevelObject(of: archivedClass, forKey: NSKeyedArchiveRootObjectKey)
        else { throw CocoaError(.coderReadCorrupt) }
        return object
    }
    #endif
}
