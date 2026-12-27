//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit
import Testing

import FactoryKit
import FactoryTesting

import Defaults
import DefaultsDoubles
import EditingEngine
import Tools

@testable import Documents

@MainActor @Suite(.container)
struct PencilTests {
    private let window: NSWindow
    private let canvas: EditorCanvasView
    private let windowController: EditorWindowController

    init() throws {
        Container.shared.defaults.register { @MainActor in StubDefaultsProvider() }
        windowController = EditorWindowController(image: nil, redactionList: RedactionList())
        window = try #require(windowController.window)
        canvas = try #require((window.contentView as? NSScrollView)?.documentView as? EditorCanvasView)
    }

    @Test(arguments: [HighlighterTool.magic, .lasso, .manual])
    func doubleTappingSwitchesToTheEraserAndBack(tool: HighlighterTool) {
        canvas.highlighterTool = tool

        window.sendEvent(StubChangeModeEvent())
        #expect(canvas.highlighterTool == .eraser)

        window.sendEvent(StubChangeModeEvent())
        #expect(canvas.highlighterTool == tool)
    }

    @Test func doubleTappingAfterChoosingTheEraserSwitchesToTheToolBeforeIt() {
        canvas.highlighterTool = .lasso
        canvas.highlighterTool = .eraser
        canvas.highlighterTool = .eraser

        window.sendEvent(StubChangeModeEvent())

        #expect(canvas.highlighterTool == .lasso)
    }
}
#endif
