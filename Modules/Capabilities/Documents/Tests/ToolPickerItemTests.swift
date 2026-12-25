//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit
import Testing

import FactoryKit
import FactoryTesting

import Defaults
import DefaultsDoubles
import Detections
import EditingEngine
import Logging
import LoggingDoubles
import Tools

@testable import Documents

@MainActor @Suite(.container)
struct ToolPickerItemTests {
    init() {
        Container.shared.defaults.register { @MainActor in StubDefaultsProvider() }
        Container.shared.logger.register { StubLogger() }
        Container.shared.textDetector.register { StubTextDetector() }
    }

    @Test func listsEveryToolAndChecksTheDefaultOne() throws {
        let item = try toolPickerItem(in: makeWindowController())

        #expect(item.menu.items.map(\.title) == ["Magic Highlighter", "Magic Lasso", "Manual Highlighter", "Eraser"])
        #expect(item.menu.items.map(\.state) == [.on, .off, .off, .off])
        #expect(item.image?.accessibilityDescription == "Magic Highlighter")
    }

    @Test func pickingAToolChecksItAndShowsItInTheToolbar() throws {
        let windowController = try makeWindowController()
        let item = try toolPickerItem(in: windowController)

        try pick(.eraser, in: windowController)

        #expect(windowController.highlighterTool == .eraser)
        #expect(item.menu.items.map(\.state) == [.off, .off, .off, .on])
        #expect(item.image?.accessibilityDescription == "Eraser")
        #expect(item.toolTip == "Eraser")
    }

    @Test func validatingShowsAToolThatWasChangedElsewhere() throws {
        let windowController = try makeWindowController()
        let item = try toolPickerItem(in: windowController)

        windowController.highlighterTool = .lasso
        item.validate()

        #expect(item.menu.items.map(\.state) == [.off, .on, .off, .off])
        #expect(item.image?.accessibilityDescription == "Magic Lasso")
    }

    // there's no text where this drags, so the magic highlighter doesn't redact anything
    @Test func pickingAToolChangesWhatDragsDo() throws {
        let windowController = try makeWindowController()
        let editor = try TestEditor(windowController)
        let points = [CGPoint(x: 50, y: 50), CGPoint(x: 350, y: 50)]

        editor.drag(points)
        #expect(editor.redactionList.redactions.isEmpty)

        try pick(.manual, in: windowController)
        editor.drag(points)
        #expect(editor.redactionList.redactions.count == 1)

        try pick(.eraser, in: windowController)
        editor.drag([CGPoint(x: 200, y: 10), CGPoint(x: 200, y: 90)])
        #expect(editor.redactionList.redactions.isEmpty)
    }

    @Test func everyWindowHasItsOwnTool() throws {
        let windowController = try makeWindowController()
        let otherWindowController = try makeWindowController()

        try pick(.manual, in: windowController)

        let otherItem = try toolPickerItem(in: otherWindowController)
        otherItem.validate()
        #expect(otherWindowController.highlighterTool == .magic)
        #expect(otherItem.menu.items.map(\.state) == [.on, .off, .off, .off])
    }

    // MARK: Helpers

    private func makeWindowController() throws -> EditorWindowController {
        let image = try #require(NSImage(data: ImageDocumentTests.pngData(width: 400, height: 200)))
        return EditorWindowController(image: image, redactionList: RedactionList())
    }

    private func toolPickerItem(in windowController: EditorWindowController) throws -> ToolPickerItem {
        let items = try #require(windowController.window?.toolbar?.items)
        return try #require(items.compactMap { $0 as? ToolPickerItem }.first)
    }

    private func pick(_ tool: HighlighterTool, in windowController: EditorWindowController) throws {
        let index = try #require(HighlighterTool.allCases.firstIndex(of: tool))
        try toolPickerItem(in: windowController).menu.performActionForItem(at: index)
    }
}
#endif
