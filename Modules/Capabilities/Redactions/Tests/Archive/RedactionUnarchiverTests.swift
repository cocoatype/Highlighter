//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if !canImport(UIKit)
import CoreGraphics
import Foundation
import Testing

import DesignSystem

@testable import Redactions

struct RedactionUnarchiverTests {
    @Test func colorKeepsFullPrecision() throws {
        let data = try archive(className: "UIColor", values: [
            "UIRed": Float(0.1), "UIRed-Double": 0.1,
            "UIGreen": Float(0.2), "UIGreen-Double": 0.2,
            "UIBlue": Float(1),
            "UIAlpha": Float(0.9), "UIAlpha-Double": 0.9,
        ])

        #expect(try RedactionUnarchiver.rgb(from: data) == RGB(red: 0.1, green: 0.2, blue: 1, alpha: 0.9))
    }

    // UIKit archives this for `UIColor(displayP3Red: 1, green: 0.2, blue: 0.1, alpha: 1)`
    @Test func wideGamutColorIsNotClamped() throws {
        let red = Float(1.090177297592163), green = Float(-0.08307886868715286), blue = Float(-0.10746034234762192)
        let data = try archive(className: "UIColor", values: [
            "UIRed": red,
            "UIGreen": green,
            "UIBlue": blue,
            "UIAlpha": Float(1),
        ])

        let rgb = try RedactionUnarchiver.rgb(from: data)

        #expect(rgb == RGB(red: Double(red), green: Double(green), blue: Double(blue), alpha: 1))
    }

    @Test func whiteColorDecodesAsGray() throws {
        let data = try archive(className: "UIColor", values: ["UIWhite": Float(0.5), "UIAlpha": Float(1)])

        #expect(try RedactionUnarchiver.rgb(from: data) == RGB(red: 0.5, green: 0.5, blue: 0.5, alpha: 1))
    }

    @Test(arguments: [
        ["UIWhite": 0.5],
        ["UIAlpha": 1],
        ["UIRed": 1, "UIGreen": 1, "UIAlpha": 1],
        ["UIWhite": .nan, "UIAlpha": 1],
        ["UIWhite": 0.5, "UIAlpha": .infinity],
    ] as [[String: Double]])
    func invalidColorThrows(values: [String: Double]) throws {
        let data = try archive(className: "UIColor", values: values)

        #expect(throws: (any Error).self) { try RedactionUnarchiver.rgb(from: data) }
    }

    @Test func colorComponentOfWrongTypeThrows() throws {
        let data = try archive(className: "UIColor", values: ["UIWhite": "0.5", "UIAlpha": 1.0])

        #expect(throws: (any Error).self) { try RedactionUnarchiver.rgb(from: data) }
    }

    @Test(arguments: [
        ["UIBezierPathLineWidthKey": Double.nan],
        ["UIBezierPathLineWidthKey": -1.0],
        ["UIBezierPathLineCapStyleKey": 7],
        ["UIBezierPathLineJoinStyleKey": -1],
        ["UIBezierPathCGPathDataKey": Data([1, 2, 3])],
        ["UIBezierPathCGPathDataKey": "path"],
    ] as [[String: any Sendable]])
    func invalidPathThrows(values: [String: any Sendable]) throws {
        let validValues: [String: any Sendable] = ["UIBezierPathCGPathDataKey": Data(), "UIBezierPathLineWidthKey": 20.0]
        let validData = try archive(className: "UIBezierPath", values: validValues)
        #expect(try RedactionUnarchiver.path(from: validData)?.lineWidth == 20)

        let data = try archive(className: "UIBezierPath", values: validValues.merging(values) { $1 })
        #expect(throws: (any Error).self) { try RedactionUnarchiver.path(from: data) }
    }

    @Test func otherClassesThrow() throws {
        let color = try archive(className: "UIColor", values: ["UIWhite": 0.5, "UIAlpha": 1.0])
        #expect(throws: (any Error).self) { try RedactionUnarchiver.path(from: color) }

        let date = try NSKeyedArchiver.archivedData(withRootObject: Date(), requiringSecureCoding: true)
        #expect(throws: (any Error).self) { try RedactionUnarchiver.rgb(from: date) }
    }

    @Test func dataThatIsNotAnArchiveThrows() {
        #expect(throws: (any Error).self) { try RedactionUnarchiver.rgb(from: Data()) }
        #expect(throws: (any Error).self) { try RedactionUnarchiver.path(from: Data([1, 2, 3])) }
    }

    private func archive(className: String, values: [String: any Sendable]) throws -> Data {
        let archiver = NSKeyedArchiver(requiringSecureCoding: true)
        archiver.setClassName(className, for: StubArchivedObject.self)
        archiver.encode(StubArchivedObject(values: values), forKey: NSKeyedArchiveRootObjectKey)
        return archiver.encodedData
    }
}
#endif
