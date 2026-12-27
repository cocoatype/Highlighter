//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit
import Testing

@testable import SettingsWindow

@MainActor
struct WordAdditionViewControllerTests {
    @Test func addButtonNeedsAWord() {
        let viewController = WordAdditionViewController { _ in }
        _ = viewController.view
        #expect(viewController.addButton.isEnabled == false)

        type("secret", in: viewController)
        #expect(viewController.addButton.isEnabled)

        type("", in: viewController)
        #expect(viewController.addButton.isEnabled == false)
    }

    @Test func addButtonReportsTheWord() {
        var words = [String]()
        let viewController = WordAdditionViewController { words.append($0) }
        _ = viewController.view

        type("secret", in: viewController)
        viewController.addButton.performClick(nil)

        #expect(words == ["secret"])
    }

    @Test func returnAddsAndEscapeCancels() {
        let viewController = WordAdditionViewController { _ in }
        _ = viewController.view

        #expect(viewController.addButton.keyEquivalent == "\r")
        #expect(viewController.cancelButton.keyEquivalent == "\u{1b}")
    }

    private func type(_ word: String, in viewController: WordAdditionViewController) {
        viewController.textField.stringValue = word
        viewController.controlTextDidChange(Notification(name: NSControl.textDidChangeNotification))
    }
}
#endif
