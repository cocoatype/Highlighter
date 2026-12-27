//  Created by Geoff Pado on 10/19/23.
//  Copyright © 2023 Cocoatype, LLC. All rights reserved.

import CoreGraphics
import XCTest

import Geometry

@testable import Observations
@testable import Redactions

final class CGPathExtensionsTests: XCTestCase {
    func testCreatingShape() throws {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: 0, y: 0))
        path.addLine(to: CGPoint(x: 0, y: 5))
        path.addLine(to: CGPoint(x: 5, y: 5))
        path.addLine(to: CGPoint(x: 5, y: 0))
        path.closeSubpath()

        let shape = try XCTUnwrap(path.shape)
        XCTAssertEqual(shape, Shape.sample)
    }

    func testCreatingShapeIgnoresCurvesAndUsesFirstFourPoints() throws {
        let path = CGMutablePath()
        path.move(to: CGPoint(x: 0, y: 0))
        path.addCurve(to: CGPoint(x: 9, y: 9), control1: CGPoint(x: 7, y: 7), control2: CGPoint(x: 8, y: 8))
        path.addLine(to: CGPoint(x: 0, y: 5))
        path.addQuadCurve(to: CGPoint(x: 9, y: 9), control: CGPoint(x: 7, y: 7))
        path.closeSubpath()
        path.move(to: CGPoint(x: 5, y: 5))
        path.addLine(to: CGPoint(x: 5, y: 0))
        path.addLine(to: CGPoint(x: 20, y: 20))
        path.closeSubpath()

        let shape = try XCTUnwrap(path.shape)
        XCTAssertEqual(shape, Shape.sample)
    }
}
