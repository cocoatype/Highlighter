//  Created by Geoff Pado on 12/20/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics
import Foundation
import Testing

import DesignSystem
import Geometry
import Observations
import Redactions

@testable import EditingEngine

struct PreviewRedactionGeneratorTests {
    private let rgb = RGB(hex: 0x336699)
    private var generator: PreviewRedactionGenerator { PreviewRedactionGenerator(rgb: rgb) }

    // MARK: Full text

    @Test func fullTextMakesOneRedactionForEachTextObservation() async throws {
        let firstUUID = UUID()
        let first = [observation(x: 0, uuid: firstUUID), observation(x: 10, uuid: firstUUID)]
        let second = observation(x: 50)

        let redactions = await generator.fullTextRedactions(
            detectedCharacterObservations: [],
            recognizedCharacterObservations: first + [second]
        )

        #expect(redactions.count == 2)
        #expect(redactions.contains(try #require(Redaction(first, rgb: rgb))))
        #expect(redactions.contains(try #require(Redaction([second], rgb: rgb))))
    }

    @Test func fullTextIncludesDetectedTextThatWasNotRecognized() async throws {
        let detected = observation(x: 0)
        let recognized = observation(x: 50)

        let redactions = await generator.fullTextRedactions(
            detectedCharacterObservations: [detected],
            recognizedCharacterObservations: [recognized]
        )

        #expect(redactions.count == 2)
        #expect(redactions.contains(try #require(Redaction([detected], rgb: rgb))))
        #expect(redactions.contains(try #require(Redaction([recognized], rgb: rgb))))
    }

    @Test func fullTextWithoutObservationsMakesNoRedactions() async {
        let redactions = await generator.fullTextRedactions(
            detectedCharacterObservations: [],
            recognizedCharacterObservations: []
        )

        #expect(redactions.isEmpty)
    }

    // MARK: Seek

    @Test func seekMakesOneRedactionForEachCharacterObservationInOrder() throws {
        let uuid = UUID()
        let first = observation(x: 0, uuid: uuid)
        let second = observation(x: 10, uuid: uuid)

        let redactions = generator.seekRedactions(for: [first, second])

        #expect(redactions == [
            try #require(Redaction([first], rgb: rgb)),
            try #require(Redaction([second], rgb: rgb)),
        ])
    }

    @Test func seekWithoutObservationsMakesNoRedactions() {
        #expect(generator.seekRedactions(for: []).isEmpty)
    }

    // MARK: Helpers

    private func observation(x: Double, uuid: UUID = UUID()) -> CharacterObservation {
        let bounds = Shape(
            bottomLeft: CGPoint(x: x, y: 10),
            bottomRight: CGPoint(x: x + 10, y: 10),
            topLeft: CGPoint(x: x, y: 0),
            topRight: CGPoint(x: x + 10, y: 0)
        )
        return CharacterObservation(bounds: bounds, textObservationUUID: uuid)
    }
}
