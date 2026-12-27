//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit
import Testing

import FactoryKit
import FactoryTesting

import DesignSystem
import Detections
import EditingEngine
import Geometry
import Logging
import LoggingDoubles
import MainMenu
import Redactions
import SeekUI

@testable import Documents

/// The only text in the image is the word "text".
@MainActor @Suite(.container)
struct FindTests {
    private let redactionList: RedactionList
    private let windowController: EditorWindowController
    private let window: NSWindow
    private let canvas: EditorCanvasView

    init() async throws {
        Container.shared.logger.register { StubLogger() }
        redactionList = RedactionList()
        windowController = EditorWindowController(image: nil, redactionList: redactionList)
        window = try #require(windowController.window)
        canvas = try #require((window.contentView as? NSScrollView)?.documentView as? EditorCanvasView)

        let image = try DetectableImage.blank(width: 400, height: 200)
        canvas.textObservations = []
        canvas.recognizedTextObservations = try await StubTextDetector().recognizeText(in: image)
        await canvas.redactableCharacterObservationsUpdated()
        canvas.color = RGB(hex: 0x336699)
    }

    @Test func toggling() {
        #expect(windowController.isFindVisible == false)

        windowController.toggleFind(nil)
        #expect(windowController.isFindVisible)
        #expect(window.titlebarAccessoryViewControllers.count == 1)
        #expect(window.firstResponder is NSTextView)

        windowController.toggleFind(nil)
        #expect(windowController.isFindVisible == false)
        #expect(window.titlebarAccessoryViewControllers.isEmpty)
    }

    @Test func theToolbarItemTogglesFind() throws {
        let items = try #require(window.toolbar?.items)
        let item = try #require(items.first { $0.itemIdentifier == FindItem.identifier })
        let action = try #require(item.action)
        #expect(item.label == "Search")

        #expect(NSApplication.shared.sendAction(action, to: item.target, from: item))
        #expect(windowController.isFindVisible)

        #expect(NSApplication.shared.sendAction(action, to: item.target, from: item))
        #expect(windowController.isFindVisible == false)
    }

    // the menu item doesn't have a target, so this is how it gets to the window controller from the search field
    @Test func theMenuItemReachesTheWindowControllerFromTheSearchField() {
        windowController.showFind(nil)

        var responder = window.firstResponder
        while let current = responder, current.responds(to: #selector((any FindMenuActions).toggleFind(_:))) == false {
            responder = current.nextResponder
        }

        #expect(responder === windowController)
    }

    @Test func showingFindAgainKeepsTheSameSearch() throws {
        windowController.showFind(nil)
        try type("text")
        windowController.showFind(nil)

        #expect(window.titlebarAccessoryViewControllers.count == 1)
        #expect(canvas.seekPreviewObservations.isEmpty == false)
    }

    @Test func typingShowsMatchesWithoutRedactingThem() throws {
        windowController.showFind(nil)

        try type("text")
        #expect(canvas.seekOverlayView.redactions.map(\.rgb) == [RGB(hex: 0x336699)])
        #expect(abs(canvas.seekOverlayView.alphaValue - 0.4) < 0.001)
        #expect(redactionList.redactions.isEmpty)

        try type("other")
        #expect(canvas.seekOverlayView.redactions.isEmpty)
        #expect(canvas.seekOverlayView.alphaValue == 0)
    }

    @Test func finishingRedactsTheMatchesAndHidesFind() throws {
        windowController.showFind(nil)
        try type("text")

        try press(#selector(NSResponder.insertNewline(_:)))

        #expect(redactionList.redactions.map(\.rgb) == [RGB(hex: 0x336699)])
        #expect(windowController.isFindVisible == false)
        #expect(canvas.seekOverlayView.redactions.isEmpty)
    }

    @Test func cancelingHidesFindWithoutRedacting() throws {
        windowController.showFind(nil)
        try type("text")

        try press(#selector(NSResponder.cancelOperation(_:)))

        #expect(redactionList.redactions.isEmpty)
        #expect(windowController.isFindVisible == false)
        #expect(canvas.seekOverlayView.redactions.isEmpty)
    }

    // input methods for languages like Japanese mark text until the user has chosen what to insert
    @Test func hidingFindWithMarkedTextDoesNotShowMatches() throws {
        windowController.showFind(nil)
        let fieldEditor = try #require(window.firstResponder as? NSTextView)
        fieldEditor.setMarkedText(
            "text",
            selectedRange: NSRange(location: 4, length: 0),
            replacementRange: NSRange(location: 0, length: 0)
        )

        windowController.hideFind(nil)

        #expect(canvas.seekPreviewObservations.isEmpty)
    }

    @Test func showingFindDoesNotResizeSmallWindows() {
        let size = NSSize(width: 200, height: 200)
        window.setContentSize(size)
        window.layoutIfNeeded()

        windowController.showFind(nil)
        window.layoutIfNeeded()

        #expect(window.frame.width == size.width)
    }

    // MARK: Helpers

    /// Replaces the search text.
    private func type(_ text: String) throws {
        let fieldEditor = try #require(window.firstResponder as? NSTextView)
        fieldEditor.insertText(text, replacementRange: NSRange(location: 0, length: fieldEditor.string.utf16.count))
    }

    private func press(_ command: Selector) throws {
        try #require(window.firstResponder as? NSTextView).doCommand(by: command)
    }
}
#endif
