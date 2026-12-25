//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Foundation
import Testing

import struct Observations.RecognizedText
import struct Observations.RecognizedTextObservation

@testable import Editing

@MainActor
struct PhotoEditingScrollViewRedactableObservationsTests {
    @Test func waitingForUpdatesProvidesObservationsForRecognizedText() async throws {
        let scrollView = PhotoEditingScrollView()
        let recognizedText = RecognizedText(recognizedText: StubVisionText("secret"), uuid: UUID())
        let observation = try #require(RecognizedTextObservation(recognizedText, imageSize: CGSize(width: 100, height: 100)))

        scrollView.textObservations = []
        scrollView.recognizedTextObservations = [observation]
        await scrollView.redactableCharacterObservationsUpdated()

        #expect(scrollView.redactableCharacterObservations.isEmpty == false)

        scrollView.redact(scrollView.redactableCharacterObservations, joinSiblings: false)
        #expect(scrollView.redactions.isEmpty == false)
    }
}
