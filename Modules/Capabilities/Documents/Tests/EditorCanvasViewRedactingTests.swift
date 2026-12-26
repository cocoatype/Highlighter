//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit
import Foundation
import Testing

import DesignSystem
import Detections
import EditingEngine
import Geometry
import Observations
import Redactions

@testable import Documents

@MainActor
struct EditorCanvasViewRedactingTests {
    private let redactionList = RedactionList()
    private let canvas: EditorCanvasView

    init() {
        canvas = EditorCanvasView(
            image: nil,
            pixelSize: CGSize(width: 400, height: 200),
            redactionList: redactionList
        )
        canvas.color = RGB(hex: 0x336699)
    }

    @Test func redactingObservationsAddsARedactionForEachOfThem() {
        let observations = [Self.observation(x: 0), Self.observation(x: 100)]

        canvas.redact(observations, joinSiblings: false)

        #expect(redactionList.redactions == observations.map { Redaction($0, rgb: RGB(hex: 0x336699)) })
    }

    @Test func joiningSiblingsAddsOneRedactionForWordsInTheSameLine() async throws {
        let image = try DetectableImage.blank(width: 400, height: 200)
        let words = try await StubTextDetector().recognizeText(in: image).flatMap(\.allWordObservations)

        canvas.redact(words + words, joinSiblings: true)

        #expect(redactionList.redactions.count == 1)
        #expect(redactionList.redactions.first?.parts.count == 1)
    }

    @Test func unredactingRemovesRedactionsOfAnyColorForThatObservation() {
        let other = Self.observation(x: 100)
        canvas.redact([Self.observation(x: 0), other], joinSiblings: false)
        canvas.color = RGB(hex: 0x000000)
        canvas.redact([Self.observation(x: 0)], joinSiblings: false)

        canvas.unredact(Self.observation(x: 0))

        #expect(redactionList.redactions == [Redaction(other, rgb: RGB(hex: 0x336699))])
    }

    private static func observation(x: CGFloat) -> CharacterObservation {
        CharacterObservation(
            bounds: Shape(
                bottomLeft: CGPoint(x: x, y: 20),
                bottomRight: CGPoint(x: x + 50, y: 20),
                topLeft: CGPoint(x: x, y: 0),
                topRight: CGPoint(x: x + 50, y: 0)
            ),
            textObservationUUID: UUID()
        )
    }
}
#endif
