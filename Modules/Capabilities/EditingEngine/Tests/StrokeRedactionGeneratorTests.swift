//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics
import Foundation
import Testing

import DesignSystem
import Geometry
import Observations
import Redactions
import Tools

@testable import EditingEngine

struct StrokeRedactionGeneratorTests {
    private let rgb = RGB(hex: 0x336699)

    // MARK: Magic

    @Test func magicRedactsTextWithCenterUnderStroke() throws {
        let uuid = UUID()
        let covered = [observation(centerX: 20, centerY: 50, uuid: uuid), observation(centerX: 40, centerY: 59, uuid: uuid)]
        let outside = [observation(centerX: 40, centerY: 61), observation(centerX: 95, centerY: 50)]

        let redaction = generator(for: .magic).redaction(for: horizontalStroke, characterObservations: covered + outside)

        #expect(redaction == Redaction(covered, rgb: rgb))
        #expect(try #require(redaction).parts.count == 1)
    }

    @Test func magicWithoutCoveredTextMakesNoRedaction() {
        let outside = observation(centerX: 40, centerY: 80)

        #expect(generator(for: .magic).redaction(for: horizontalStroke, characterObservations: [outside]) == nil)
        #expect(generator(for: .magic).redaction(for: horizontalStroke, characterObservations: []) == nil)
    }

    // MARK: Lasso

    @Test func lassoRedactsTextWithCenterInsideUnclosedPath() {
        let path = strokePath(through: [(0, 0), (100, 0), (100, 100), (0, 100)])
        let inside = observation(centerX: 50, centerY: 50)
        // under the stroke itself, but not inside the lasso
        let onStroke = observation(centerX: 50, centerY: -5)
        let outside = observation(centerX: 150, centerY: 50)

        let redaction = generator(for: .lasso).redaction(for: path, characterObservations: [inside, onStroke, outside])

        #expect(redaction == Redaction([inside], rgb: rgb))
    }

    @Test func lassoSkipsAreaEnclosedTwice() {
        // an outer square, then a smaller square inside it in the same direction
        let path = strokePath(through: [
            (0, 0), (100, 0), (100, 100), (0, 100), (0, 0),
            (25, 25), (75, 25), (75, 75), (25, 75), (25, 25), (0, 0),
        ])
        let enclosedOnce = observation(centerX: 90, centerY: 50)
        let enclosedTwice = observation(centerX: 50, centerY: 50)

        let redaction = generator(for: .lasso).redaction(for: path, characterObservations: [enclosedOnce, enclosedTwice])

        #expect(redaction == Redaction([enclosedOnce], rgb: rgb))
    }

    @Test func lassoWithoutEnclosedTextMakesNoRedaction() {
        let covered = observation(centerX: 40, centerY: 55)

        #expect(generator(for: .lasso).redaction(for: horizontalStroke, characterObservations: [covered]) == nil)
    }

    // MARK: Manual

    @Test func manualRedactsStrokeWithoutText() {
        let redaction = generator(for: .manual).redaction(for: horizontalStroke, characterObservations: [])

        #expect(redaction == Redaction(rgb: rgb, parts: [.path(horizontalStroke)]))
    }

    @Test func manualIgnoresText() {
        let covered = observation(centerX: 20, centerY: 50)

        let redaction = generator(for: .manual).redaction(for: horizontalStroke, characterObservations: [covered])

        #expect(redaction == Redaction(rgb: rgb, parts: [.path(horizontalStroke)]))
    }

    // MARK: Eraser

    @Test func eraserMakesNoRedaction() {
        let covered = observation(centerX: 20, centerY: 50)

        #expect(generator(for: .eraser).redaction(for: horizontalStroke, characterObservations: [covered]) == nil)
    }

    // MARK: Helpers

    /// A stroke that covers (0, 40) to (90, 60).
    private var horizontalStroke: RedactionPath { strokePath(through: [(0, 50), (90, 50)]) }

    private func generator(for tool: HighlighterTool) -> StrokeRedactionGenerator {
        StrokeRedactionGenerator(tool: tool, rgb: rgb)
    }

    /// A path with the same drawing properties as a stroke drawn in the editing view.
    private func strokePath(through points: [(x: Double, y: Double)]) -> RedactionPath {
        let path = CGMutablePath()
        path.addLines(between: points.map { CGPoint(x: $0.x, y: $0.y) })
        return RedactionPath(
            cgPath: path,
            lineWidth: 20,
            lineCapStyle: .butt,
            lineJoinStyle: .bevel,
            miterLimit: 10,
            flatness: 0.6,
            usesEvenOddFillRule: true
        )
    }

    private func observation(centerX: Double, centerY: Double, uuid: UUID = UUID()) -> CharacterObservation {
        let bounds = Shape(
            bottomLeft: CGPoint(x: centerX - 5, y: centerY + 5),
            bottomRight: CGPoint(x: centerX + 5, y: centerY + 5),
            topLeft: CGPoint(x: centerX - 5, y: centerY - 5),
            topRight: CGPoint(x: centerX + 5, y: centerY - 5)
        )
        return CharacterObservation(bounds: bounds, textObservationUUID: uuid)
    }
}
