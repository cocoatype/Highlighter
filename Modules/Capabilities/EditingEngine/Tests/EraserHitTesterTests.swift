//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics
import Testing

import FactoryKit
import FactoryTesting

import DesignSystem
import Geometry

@testable import EditingEngine
@testable import Redactions

@Suite(.container)
struct EraserHitTesterTests {
    private let tester: EraserHitTester

    init() {
        // Editing registers its own finder, which these tests can pick up when they run in the same process.
        if #available(iOS 16.0, macOS 13.0, *) {
            Container.shared.eraserIntersectionFinder.register { OverlapIntersectionFinder() }
        }
        tester = EraserHitTester()
    }

    // MARK: Shapes

    @Test func strokeCrossingShapeTouchesIt() {
        #expect(tester.redactions(in: [shape], touchedBy: stroke(from: (200, 50), to: (200, 250))) == [shape])
    }

    @Test func strokeEndingInsideShapeTouchesIt() {
        #expect(tester.redactions(in: [shape], touchedBy: stroke(from: (50, 140), to: (150, 140))) == [shape])
    }

    @Test func strokeInsideShapeDoesNotTouchIt() {
        #expect(tester.redactions(in: [shape], touchedBy: stroke(from: (150, 140), to: (250, 140))).isEmpty)
    }

    @Test func strokeOutsideShapeDoesNotTouchIt() {
        #expect(tester.redactions(in: [shape], touchedBy: stroke(from: (110, 80), to: (290, 80))).isEmpty)
    }

    // MARK: Paths

    @Test func strokeCrossingPathTouchesIt() {
        #expect(tester.redactions(in: [path], touchedBy: stroke(from: (200, 250), to: (200, 350))) == [path])
    }

    @Test func pathIsTouchedAcrossItsWholeWidth() {
        #expect(tester.redactions(in: [path], touchedBy: stroke(from: (120, 309), to: (280, 309))) == [path])
        #expect(tester.redactions(in: [path], touchedBy: stroke(from: (120, 311), to: (280, 311))).isEmpty)
    }

    // MARK: Multiple redactions

    @Test func onlyTouchedRedactionsAreReturnedInOrder() {
        let other = Redaction(rgb: rgb, parts: [.path(stroke(from: (500, 100), to: (600, 100)))])

        let touched = tester.redactions(in: [path, other, shape], touchedBy: stroke(from: (200, 50), to: (200, 350)))

        #expect(touched == [path, shape])
    }

    @Test func touchingOnePartTouchesTheRedaction() {
        let redaction = Redaction(rgb: rgb, parts: shape.parts + path.parts)

        #expect(tester.redactions(in: [redaction], touchedBy: stroke(from: (200, 250), to: (200, 350))) == [redaction])
    }

    // MARK: Helpers

    private let rgb = RGB(hex: 0x336699)

    /// A rectangle from (100, 100) to (300, 180).
    private var shape: Redaction {
        Redaction(rgb: rgb, parts: [
            .shape(Shape(
                bottomLeft: CGPoint(x: 100, y: 180),
                bottomRight: CGPoint(x: 300, y: 180),
                topLeft: CGPoint(x: 100, y: 100),
                topRight: CGPoint(x: 300, y: 100)
            )),
        ])
    }

    /// A stroke that covers (100, 295) to (300, 305).
    private var path: Redaction {
        Redaction(rgb: rgb, parts: [.path(stroke(from: (100, 300), to: (300, 300)))])
    }

    private func stroke(from start: (x: Double, y: Double), to end: (x: Double, y: Double)) -> RedactionPath {
        RedactionPath(
            elements: [.move(to: CGPoint(x: start.x, y: start.y)), .line(to: CGPoint(x: end.x, y: end.y))],
            lineWidth: 10,
            lineCapStyle: .butt,
            lineJoinStyle: .bevel,
            miterLimit: 10,
            flatness: 0.6,
            usesEvenOddFillRule: true
        )
    }
}
