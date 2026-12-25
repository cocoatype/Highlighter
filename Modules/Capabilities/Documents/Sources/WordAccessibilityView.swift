//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

import EditingEngine
import Observations
import Redactions

/// Lets VoiceOver move between the words in the image, and between the redacted words with a rotor. It draws nothing.
///
/// The view's bounds need to be the size of the image in pixels, which is the space that observations are in.
final class WordAccessibilityView: NSView, NSAccessibilityCustomRotorItemSearchDelegate {
    /// Called when a word is pressed.
    var onActivate: ((WordObservation, AccessibleWord.Activation) -> Void)?

    /// The words in the image, in reading order.
    var words = [AccessibleWord]() {
        didSet {
            wordElements = words.map { WordAccessibilityElement(word: $0, in: self) }
            setAccessibilityChildren(wordElements)
            NSAccessibility.post(element: self, notification: .layoutChanged)
        }
    }

    var redactions: [Redaction] { redactionList.redactions }

    init(redactionList: RedactionList) {
        self.redactionList = redactionList
        super.init(frame: .zero)

        setAccessibilityElement(true)
        setAccessibilityRole(.group)
        setAccessibilityCustomRotors([
            NSAccessibilityCustomRotor(label: RedactedWordRotor.name, itemSearchDelegate: self),
        ])
    }

    // observations have their origin at the top left
    override var isFlipped: Bool { true }

    // clicks go to the views underneath
    override func hitTest(_ point: NSPoint) -> NSView? { nil }

    // MARK: Rotor

    func rotor(
        _ rotor: NSAccessibilityCustomRotor,
        resultFor searchParameters: NSAccessibilityCustomRotor.SearchParameters
    ) -> NSAccessibilityCustomRotor.ItemResult? {
        let currentIndex = wordElements.firstIndex { $0 === searchParameters.currentItem?.targetElement }

        // without a current item, the search starts from outside of the list, so that it includes every word
        let result = switch searchParameters.searchDirection {
        case .previous:
            redactedWordElement(.previous, from: currentIndex ?? wordElements.endIndex, matching: searchParameters.filterString)
        case .next:
            redactedWordElement(.next, from: currentIndex ?? wordElements.startIndex - 1, matching: searchParameters.filterString)
        @unknown default:
            nil as WordAccessibilityElement?
        }

        return result.map { NSAccessibilityCustomRotor.ItemResult(targetElement: $0) }
    }

    /// - Parameter filter: What the user typed to narrow down the rotor's items, which is empty if they haven't.
    private func redactedWordElement(
        _ direction: RedactedWordRotor.Direction,
        from startIndex: Int,
        matching filter: String
    ) -> WordAccessibilityElement? {
        var index = startIndex
        while let foundIndex = RedactedWordRotor.indexOfRedactedWord(direction, from: index, in: words, redactions: redactions) {
            guard filter.isEmpty == false, words[foundIndex].label.localizedCaseInsensitiveContains(filter) == false
            else { return wordElements[foundIndex] }
            index = foundIndex
        }
        return nil
    }

    // MARK: Boilerplate

    private let redactionList: RedactionList
    private(set) var wordElements = [WordAccessibilityElement]()

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
#endif
