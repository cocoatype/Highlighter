//  Created by Geoff Pado on 12/21/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics
import Testing

import Tools

@testable import EditingEngine

struct StrokePathTests {
    private let stroke = StrokePath(startingAt: CGPoint(x: 0, y: 0), zoomScale: 1)

    // MARK: Smoothing

    @Test func startsAtFirstPoint() {
        #expect(stroke.cgPath == path { $0.move(to: CGPoint(x: 0, y: 0)) })
    }

    @Test func firstMoveAddsLineToMidpoint() {
        stroke.move(to: CGPoint(x: 10, y: 20))

        #expect(stroke.cgPath == path {
            $0.move(to: CGPoint(x: 0, y: 0))
            $0.addLine(to: CGPoint(x: 5, y: 10))
        })
    }

    @Test func laterMovesAddCurvesBetweenMidpoints() {
        stroke.move(to: CGPoint(x: 10, y: 20))
        stroke.move(to: CGPoint(x: 30, y: 20))
        stroke.move(to: CGPoint(x: 30, y: 40))

        #expect(stroke.cgPath == path {
            $0.move(to: CGPoint(x: 0, y: 0))
            $0.addLine(to: CGPoint(x: 5, y: 10))
            $0.addQuadCurve(to: CGPoint(x: 20, y: 20), control: CGPoint(x: 10, y: 20))
            $0.addQuadCurve(to: CGPoint(x: 30, y: 30), control: CGPoint(x: 30, y: 20))
        })
    }

    @Test func endingAddsLineToLastPoint() {
        stroke.move(to: CGPoint(x: 10, y: 20))
        stroke.end(at: CGPoint(x: 12, y: 22))

        #expect(stroke.cgPath == path {
            $0.move(to: CGPoint(x: 0, y: 0))
            $0.addLine(to: CGPoint(x: 5, y: 10))
            $0.addLine(to: CGPoint(x: 12, y: 22))
        })
    }

    @Test func returnedPathDoesNotChangeAsStrokeContinues() {
        let initialPath = stroke.cgPath

        stroke.move(to: CGPoint(x: 10, y: 20))

        #expect(initialPath == path { $0.move(to: CGPoint(x: 0, y: 0)) })
    }

    // MARK: Display

    @Test(arguments: [HighlighterTool.magic, .manual, .eraser])
    func displayPathForBrushToolsIsNotClosed(tool: HighlighterTool) {
        stroke.move(to: CGPoint(x: 10, y: 20))

        #expect(stroke.displayPath(for: tool) == stroke.cgPath)
    }

    @Test func displayPathForLassoIsClosedWithoutClosingStroke() {
        stroke.move(to: CGPoint(x: 10, y: 20))
        let openPath = stroke.cgPath

        #expect(stroke.displayPath(for: .lasso) == path {
            $0.move(to: CGPoint(x: 0, y: 0))
            $0.addLine(to: CGPoint(x: 5, y: 10))
            $0.closeSubpath()
        })
        #expect(stroke.cgPath == openPath)
    }

    // MARK: Line Width

    @Test(arguments: [(0.5, 20.0), (1, 10), (2, 5)])
    func lineWidthScalesInverselyWithZoom(zoomScale: Double, lineWidth: Double) {
        #expect(StrokePath(startingAt: .zero, zoomScale: zoomScale).lineWidth == lineWidth)
    }

    // MARK: Helpers

    private func path(_ build: (CGMutablePath) -> Void) -> CGPath {
        let path = CGMutablePath()
        build(path)
        return path
    }
}
