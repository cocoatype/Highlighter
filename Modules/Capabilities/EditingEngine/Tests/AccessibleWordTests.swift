//  Created by Geoff Pado on 12/21/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics
import Foundation
import Testing
import Vision

import DesignSystem
import Observations
import Redactions

@testable import EditingEngine

struct AccessibleWordTests {
    private let words: [AccessibleWord]
    private var word: AccessibleWord { words[1] }

    init() throws {
        words = try AccessibleWord.words(in: "one two three")
    }

    @Test func labelIsWord() {
        #expect(words.map(\.label) == ["one", "two", "three"])
    }

    @Test func wordWithoutRedactionsIsNotRedacted() {
        #expect(word.isRedacted(in: []) == false)
        #expect(word.value(in: []) == nil)
        #expect(word.activation(in: []) == .redact)
    }

    @Test(arguments: [0x000000, 0x336699])
    func wordWithMatchingRedactionOfAnyColorIsRedacted(hex: Int) {
        let redactions = [Redaction(word.observation, rgb: RGB(hex: hex))]

        #expect(word.isRedacted(in: redactions))
        #expect(word.value(in: redactions) == "Redacted")
        #expect(word.activation(in: redactions) == .unredact)
    }

    @Test func wordIsNotRedactedByRedactionsOfOtherWords() {
        let redactions = [words[0], words[2]].map { Redaction($0.observation, rgb: RGB(hex: 0x000000)) }

        #expect(word.isRedacted(in: redactions) == false)
    }
}

struct RedactedWordRotorTests {
    private let words: [AccessibleWord]

    init() throws {
        words = try AccessibleWord.words(in: "zero one two three four")
    }

    @Test func nameIsLocalized() {
        #expect(RedactedWordRotor.name == "Redacted Words")
    }

    @Test(arguments: [
        (0, Int?.some(1)),
        (1, 3),
        (2, 3),
        (3, nil),
        (4, nil),
    ])
    func nextFindsClosestRedactedWordAfterIndex(index: Int, expectedIndex: Int?) {
        #expect(foundIndex(.next, from: index) == expectedIndex)
    }

    @Test(arguments: [
        (0, Int?.none),
        (1, nil),
        (2, 1),
        (3, 1),
        (4, 3),
    ])
    func previousFindsClosestRedactedWordBeforeIndex(index: Int, expectedIndex: Int?) {
        #expect(foundIndex(.previous, from: index) == expectedIndex)
    }

    /// Searches when the words at indices 1 and 3 are redacted.
    private func foundIndex(_ direction: RedactedWordRotor.Direction, from index: Int) -> Int? {
        let redactions = [words[3], words[1]].map { Redaction($0.observation, rgb: RGB(hex: 0x000000)) }
        return RedactedWordRotor.indexOfRedactedWord(direction, from: index, in: words, redactions: redactions)
    }
}

private extension AccessibleWord {
    static func words(in string: String) throws -> [AccessibleWord] {
        let recognizedText = RecognizedText(recognizedText: StubVisionText(string: string), uuid: UUID())
        let observation = try #require(RecognizedTextObservation(recognizedText, imageSize: CGSize(width: 100, height: 100)))
        return observation.allWordObservations.map(AccessibleWord.init)
    }
}

/// Text whose characters all have the same width.
private struct StubVisionText: VisionText {
    let string: String

    func boundingBox(for range: Range<String.Index>) throws -> VNRectangleObservation? {
        let characterWidth = 1 / Double(string.count)
        return VNRectangleObservation(boundingBox: CGRect(
            x: Double(string.distance(from: string.startIndex, to: range.lowerBound)) * characterWidth,
            y: 0,
            width: Double(string.distance(from: range.lowerBound, to: range.upperBound)) * characterWidth,
            height: 1
        ))
    }
}
