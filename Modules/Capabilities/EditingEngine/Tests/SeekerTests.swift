//  Created by Geoff Pado on 12/21/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Foundation
import Testing

import FactoryKit
import FactoryTesting

import EditingEngineDoubles
import Geometry
import LoggingDoubles
import Observations

@testable import EditingEngine
@testable import Logging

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

    // MARK: Canceling

    @Test func cancelingClearsPreviewWithoutRedacting() {
        seeker.seek("secret")

        seeker.cancel()

        #expect(canvas.seekPreviewObservations.isEmpty)
        #expect(canvas.redactCalls.isEmpty)
    }

    // MARK: Telemetry

    @Test @available(iOS 18.0, macOS 15.0, *)
    func startingLogsEventOncePerSearch() {
        let (seeker, logger) = loggingSeeker()

        seeker.start()
        seeker.start()

        #expect(logger.loggedEvents.map(\.name) == ["PhotoEditingViewController.startSeeking"])
    }

    @Test(arguments: [("secret", "1"), ("missing", "0")]) @available(iOS 18.0, macOS 15.0, *)
    func finishingLogsMatchCountWithoutCanceling(query: String, matchCount: String) {
        let (seeker, logger) = loggingSeeker()

        seeker.start()
        seeker.seek(query)
        _ = seeker.finish()
        // the presenter cleans up by canceling, even after a finish
        seeker.cancel()

        #expect(logger.loggedEvents.map(\.name) == [
            "PhotoEditingViewController.startSeeking",
            "PhotoEditingViewController.finishSeeking",
        ])
        #expect(logger.loggedEvents.last?.info == ["matchCount": matchCount])
    }

    @Test @available(iOS 18.0, macOS 15.0, *)
    func cancelingLogsEventOncePerSearch() {
        let (seeker, logger) = loggingSeeker()

        seeker.start()
        seeker.seek("secret")
        seeker.cancel()
        seeker.cancel()

        #expect(logger.loggedEvents.map(\.name) == [
            "PhotoEditingViewController.startSeeking",
            "PhotoEditingViewController.cancelSeeking",
        ])
    }

    @Test @available(iOS 18.0, macOS 15.0, *)
    func cancelingWithoutSearchLogsNothing() {
        let (seeker, logger) = loggingSeeker()

        seeker.cancel()

        #expect(logger.loggedEvents.isEmpty)
    }

    // MARK: Helpers

    @available(iOS 18.0, macOS 15.0, *)
    private func loggingSeeker() -> (Seeker, SpyLogger) {
        let logger = SpyLogger()
        Container.shared.logger.register { logger }
        return (Seeker(canvas: canvas), logger)
    }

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
