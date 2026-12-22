//  Created by Geoff Pado on 12/21/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Foundation
import Testing

import FactoryKit
import FactoryTesting

import EditingEngineDoubles
import Geometry
import Logging
import LoggingDoubles
import Observations

@testable import EditingEngine

@MainActor @Suite(.container)
struct SeekerTests {
    private let secret = Self.observation(for: "secret")
    private let other = Self.observation(for: "public")
    private let canvas: SpySeekCanvas
    private let seeker: Seeker

    init() {
        Container.shared.logger.register { StubLogger() }
        canvas = SpySeekCanvas(redactableCharacterObservations: [secret, other])
        seeker = Seeker(canvas: canvas)
    }

    // MARK: Seeking

    @Test func seekingPreviewsMatches() {
        seeker.seek("secret")

        #expect(canvas.seekPreviewObservations == [secret])
        #expect(canvas.redactCalls.isEmpty)
    }

    @Test func seekingIgnoresSurroundingWhitespace() {
        seeker.seek(" \tsecret\n")

        #expect(canvas.seekPreviewObservations == [secret])
    }

    @Test func seekingAgainReplacesPreview() {
        seeker.seek("secret")
        seeker.seek("public")
        #expect(canvas.seekPreviewObservations == [other])

        seeker.seek("missing")
        #expect(canvas.seekPreviewObservations.isEmpty)
    }

    // MARK: Finishing

    @Test func finishingRedactsMatchesAndClearsPreview() {
        seeker.seek("secret")

        let didRedact = seeker.finish()

        #expect(didRedact)
        #expect(canvas.redactCalls == [.init(observations: [secret], joinSiblings: false)])
        #expect(canvas.seekPreviewObservations.isEmpty)
    }

    @Test func finishingWithoutMatchesReportsNothingRedacted() {
        seeker.seek("missing")

        let didRedact = seeker.finish()

        #expect(didRedact == false)
        #expect(canvas.redactCalls.flatMap(\.observations).isEmpty)
    }

    @Test @available(iOS 18.0, macOS 15.0, *)
    func finishingLogsEvent() {
        let logger = SpyLogger()
        Container.shared.logger.register { logger }
        let seeker = Seeker(canvas: canvas)

        seeker.seek("secret")
        #expect(logger.loggedEvents.isEmpty)

        _ = seeker.finish()
        #expect(logger.loggedEvents.map(\.name) == ["PhotoEditingViewController.finishSeeking"])
    }

    // MARK: Canceling

    @Test func cancelingClearsPreviewWithoutRedacting() {
        seeker.seek("secret")

        seeker.cancel()

        #expect(canvas.seekPreviewObservations.isEmpty)
        #expect(canvas.redactCalls.isEmpty)
    }

    // MARK: Helpers

    private static func observation(for word: String) -> CharacterObservation {
        CharacterObservation(
            bounds: Shape(bottomLeft: .zero, bottomRight: .zero, topLeft: .zero, topRight: .zero),
            textObservationUUID: UUID(),
            associatedString: word,
            range: word.startIndex..<word.endIndex
        )
    }
}

/// Ignores events. Unlike `SpyLogger`, it's available on every OS version the tests run on.
private struct StubLogger: Logger {
    func log(_ event: Event) {}
}
