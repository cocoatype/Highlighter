//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if !canImport(UIKit)
import CoreGraphics
import Foundation
import Testing

@testable import Redactions

struct ArchivedPathElementsTests {
    @Test func readsEveryElementType() throws {
        let data = Self.element(0, [1, 2])
            + Self.element(1, [3, 4])
            + Self.element(2, [5, 6, 7, 8])
            + Self.element(3, [9, 10, 11, 12, 13, 14])
            + Self.element(4, [])

        let elements = try #require(ArchivedPathElements(data: data)).elements

        #expect(elements == [
            .move(to: CGPoint(x: 1, y: 2)),
            .line(to: CGPoint(x: 3, y: 4)),
            .quadCurve(to: CGPoint(x: 7, y: 8), control: CGPoint(x: 5, y: 6)),
            .curve(to: CGPoint(x: 13, y: 14), control1: CGPoint(x: 9, y: 10), control2: CGPoint(x: 11, y: 12)),
            .closeSubpath,
        ])
    }

    @Test func emptyDataIsAnEmptyPath() throws {
        #expect(try #require(ArchivedPathElements(data: Data())).elements.isEmpty)
    }

    @Test(arguments: [
        element(0, [1, 2]).dropLast(), // truncated
        element(0, [1, 2]) + Data([1]), // trailing data
        element(0, [1, 2, 3, 4]), // too many points
        element(0, [1, 2]) + element(5, []), // unknown type
        element(0, [.nan, 2]),
        element(0, [1, .infinity]),
        element(1, [1, 2]), // no starting point
    ])
    func malformedDataIsRejected(data: Data) {
        #expect(ArchivedPathElements(data: data) == nil)
    }

    private static func element(_ type: UInt32, _ coordinates: [Float]) -> Data {
        ([type, UInt32(coordinates.count / 2)] + coordinates.map(\.bitPattern))
            .reduce(into: Data()) { data, value in
                withUnsafeBytes(of: value.littleEndian) { data.append(contentsOf: $0) }
            }
    }
}
#endif
