//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit
import Testing

@testable import SeekUI

@MainActor
struct MacSeekViewControllerTests {
    private let delegate = SpyMacSeekViewControllerDelegate()
    private let viewController = MacSeekViewController()
    private let window = NSWindow(
        contentRect: NSRect(x: 0, y: 0, width: 640, height: 480),
        styleMask: .titled,
        backing: .buffered,
        defer: true
    )

    init() {
        viewController.delegate = delegate
        window.addTitlebarAccessoryViewController(viewController)
        viewController.focus()
    }

    @Test func typingAndClearingChangeTheSearch() throws {
        try fieldEditor().insertText("secret", replacementRange: NSRange(location: 0, length: 0))
        #expect(delegate.events == [.changed("secret")])

        let searchFieldCell = try #require(viewController.searchField.cell as? NSSearchFieldCell)
        searchFieldCell.cancelButtonCell?.performClick(nil)
        #expect(delegate.events == [.changed("secret"), .changed("")])
    }

    @Test func returnFinishes() throws {
        try fieldEditor().doCommand(by: #selector(NSResponder.insertNewline(_:)))
        #expect(delegate.events == [.finished])
    }

    @Test func theButtonFinishes() {
        viewController.button.performClick(nil)
        #expect(delegate.events == [.finished])
        #expect(viewController.button.title == "Hide")
    }

    @Test func escapeCancels() throws {
        try fieldEditor().insertText("secret", replacementRange: NSRange(location: 0, length: 0))
        try fieldEditor().doCommand(by: #selector(NSResponder.cancelOperation(_:)))
        #expect(delegate.events == [.changed("secret"), .canceled])
    }

    @Test func typingDoesNotUseTheWindowsUndoManager() throws {
        let fieldEditor = try fieldEditor()
        fieldEditor.insertText("secret", replacementRange: NSRange(location: 0, length: 0))

        #expect(fieldEditor.undoManager?.canUndo == true)
        #expect(window.undoManager?.canUndo == false)
    }

    private func fieldEditor() throws -> NSTextView {
        try #require(viewController.searchField.currentEditor() as? NSTextView)
    }
}
#endif
