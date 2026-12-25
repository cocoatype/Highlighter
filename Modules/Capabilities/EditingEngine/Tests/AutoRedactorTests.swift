//  Created by Geoff Pado on 11/14/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Foundation
import Testing

import FactoryKit
import FactoryTesting

import DefaultsDoubles
import EditingEngineDoubles
import Geometry
import Observations

@testable import Defaults
@testable import EditingEngine

extension AutoRedactionTests {
    @MainActor @Suite(.container)
    struct AutoRedactorTests {
        init() {
            Container.shared.defaults.register { @MainActor in
                StubDefaultsProvider(autoRedactions: ["secret": true, "hidden": false])
            }
        }

        private let observations = ["secret", "hidden", "public"].map(Self.observation(for:))

        // MARK: Matching

        @Test func activeMatchingOnlyIncludesEnabledWords() {
            let redactor = AutoRedactor(canvas: SpyEditingCanvas())

            let matches = redactor.matchingObservations(in: observations, recognizedTextObservations: [], onlyActive: true)

            #expect(Self.matchedWords(in: matches) == ["secret"])
        }

        @Test func inactiveMatchingIncludesEveryListedWord() {
            let redactor = AutoRedactor(canvas: SpyEditingCanvas())

            let matches = redactor.matchingObservations(in: observations, recognizedTextObservations: [], onlyActive: false)

            #expect(Self.matchedWords(in: matches) == ["hidden", "secret"])
        }

        // MARK: Redacting

        @Test func autoRedactingRedactsActiveMatches() {
            let canvas = SpyEditingCanvas(redactableCharacterObservations: observations)
            let redactor = AutoRedactor(canvas: canvas)
            var redactCount = 0
            redactor.onRedact = { redactCount += 1 }

            redactor.autoRedact()

            #expect(canvas.calls == [.redact([observations[0]], joinSiblings: false)])
            #expect(redactCount == 1)
        }

        @Test func autoRedactingWithoutMatchesDoesNothing() {
            let canvas = SpyEditingCanvas(redactableCharacterObservations: [observations[2]])
            let redactor = AutoRedactor(canvas: canvas)
            redactor.onRedact = { Issue.record("Nothing should have been redacted") }

            redactor.autoRedact()

            #expect(canvas.calls.isEmpty)
        }

        @Test(arguments: [
            Keys.autoRedactionsSet.valueDidChange,
            Keys.autoRedactionsCategoryNames.valueDidChange,
            Keys.autoRedactionsCategoryAddresses.valueDidChange,
            Keys.autoRedactionsCategoryPhoneNumbers.valueDidChange,
        ])
        func changingSettingsRemovesEveryMatchThenRedactsActiveMatches(notification: Notification.Name) {
            let canvas = SpyEditingCanvas(redactableCharacterObservations: observations)
            let redactor = AutoRedactor(canvas: canvas)

            withExtendedLifetime(redactor) {
                NotificationCenter.default.post(name: notification, object: nil)
            }

            // the word list is a dictionary, so words can be removed in any order
            #expect(canvas.calls.count == 3)
            #expect(canvas.calls.prefix(2).contains(.unredact(observations[0])))
            #expect(canvas.calls.prefix(2).contains(.unredact(observations[1])))
            #expect(canvas.calls.last == .redact([observations[0]], joinSiblings: false))
        }

        // MARK: Helpers

        private nonisolated static func observation(for word: String) -> CharacterObservation {
            CharacterObservation(
                bounds: Shape(bottomLeft: .zero, bottomRight: .zero, topLeft: .zero, topRight: .zero),
                textObservationUUID: UUID(),
                associatedString: word,
                range: word.startIndex..<word.endIndex
            )
        }

        /// The words matched by the word list. Category matches have no
        /// associated word, so they're ignored.
        private static func matchedWords(in matches: [any TextObservation]) -> Set<String> {
            Set(matches.compactMap { ($0 as? CharacterObservation)?.associatedWord })
        }
    }
}
