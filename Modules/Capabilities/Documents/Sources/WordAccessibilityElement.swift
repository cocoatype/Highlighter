//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

import EditingEngine

/// Describes a word in the image to VoiceOver. Pressing it redacts the word, or removes its redaction.
final class WordAccessibilityElement: NSAccessibilityElement, NSAccessibilityButton {
    let word: AccessibleWord

    init(word: AccessibleWord, in view: WordAccessibilityView) {
        self.word = word
        self.view = view
        super.init()
    }

    override func accessibilityRole() -> NSAccessibility.Role? { .button }
    override func accessibilityLabel() -> String? { word.label }
    // elements are disabled by default, which VoiceOver describes as dimmed
    override func isAccessibilityEnabled() -> Bool { true }
    override func accessibilityParent() -> Any? { view }

    // `NSAccessibilityButton` needs this to not be optional
    override func accessibilityIdentifier() -> String { super.accessibilityIdentifier() ?? "" }

    override func accessibilityValue() -> Any? {
        view.flatMap { word.value(in: $0.redactions) }
    }

    // worked out each time it's needed, because the image moves on screen
    override func accessibilityFrame() -> NSRect {
        guard let view else { return .zero }
        return NSAccessibility.screenRect(fromView: view, rect: word.observation.bounds.boundingBox)
    }

    override func accessibilityPerformPress() -> Bool {
        guard let view else { return false }
        view.onActivate?(word.observation, word.activation(in: view.redactions))
        NSAccessibility.post(element: self, notification: .valueChanged)
        return true
    }

    private weak var view: WordAccessibilityView?
}
#endif
