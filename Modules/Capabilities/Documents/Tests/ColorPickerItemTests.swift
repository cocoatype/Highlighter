//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit
import Testing

import FactoryKit
import FactoryTesting

import Defaults
import DefaultsDoubles
import DesignSystem
import Detections
import EditingEngine
import Logging
import LoggingDoubles

@testable import Documents

/// Every window in the process shares the color panel, so these can't run at the same time.
@MainActor @Suite(.container, .serialized)
struct ColorPickerItemTests {
    init() {
        Container.shared.defaults.register { @MainActor in StubDefaultsProvider() }
        Container.shared.logger.register { StubLogger() }
        Container.shared.textDetector.register { StubTextDetector() }
    }

    @Test func theToolbarItemShowsTheColorPanelForItsWindow() throws {
        let windowController = try makeWindowController()
        let items = try #require(windowController.window?.toolbar?.items)
        let item = try #require(items.first { $0.itemIdentifier == ColorPickerItem.identifier })

        #expect(item.target === windowController)
        #expect(item.action == #selector(EditorWindowController.showColorPanel(_:)))
        #expect(item.label == "Color Picker")
        #expect(item.image?.accessibilityDescription == "Color Picker")
    }

    @Test func newRedactionsUseThePickedColor() throws {
        let windowController = try makeWindowController()
        windowController.highlighterTool = .manual
        let editor = try TestEditor(windowController)
        editor.drag([CGPoint(x: 50, y: 50), CGPoint(x: 350, y: 50)])

        becomeMain(windowController)
        defer { resignMain(windowController) }
        NSColorPanel.shared.color = NSColor(Self.blue)
        editor.drag([CGPoint(x: 50, y: 150), CGPoint(x: 350, y: 150)])

        #expect(editor.redactionList.redactions.map(\.rgb) == [Self.black, Self.blue])
    }

    @Test func pickingAColorOnlyChangesTheMainWindow() throws {
        let windowController = try makeWindowController()
        let otherWindowController = try makeWindowController()

        becomeMain(windowController)
        NSColorPanel.shared.color = NSColor(Self.blue)
        #expect(windowController.color == Self.blue)
        #expect(otherWindowController.color == Self.black)

        resignMain(windowController)
        becomeMain(otherWindowController)
        defer { resignMain(otherWindowController) }
        NSColorPanel.shared.color = NSColor(Self.red)
        #expect(windowController.color == Self.blue)
        #expect(otherWindowController.color == Self.red)
    }

    @Test func theColorPanelShowsTheColorOfTheMainWindow() throws {
        let windowController = try makeWindowController()
        let otherWindowController = try makeWindowController()
        windowController.color = Self.blue
        NSColorPanel.shared.color = NSColor(Self.red)

        becomeMain(windowController)
        #expect(RGB(color: NSColorPanel.shared.color) == Self.blue)

        resignMain(windowController)
        becomeMain(otherWindowController)
        #expect(RGB(color: NSColorPanel.shared.color) == Self.black)
        #expect(windowController.color == Self.blue)
        resignMain(otherWindowController)
    }

    // MARK: Helpers

    private static let black = RGB(hex: 0x000000)
    private static let blue = RGB(hex: 0x336699)
    private static let red = RGB(hex: 0xCC3311)

    private func makeWindowController() throws -> EditorWindowController {
        let image = try #require(NSImage(data: ImageDocumentTests.pngData(width: 400, height: 200)))
        return EditorWindowController(image: image, redactionList: RedactionList())
    }

    // Windows can't really become the main window while the app that's running the tests is in the background.
    private func becomeMain(_ windowController: EditorWindowController) {
        post(NSWindow.didBecomeMainNotification, for: windowController)
    }

    private func resignMain(_ windowController: EditorWindowController) {
        post(NSWindow.didResignMainNotification, for: windowController)
    }

    private func post(_ name: Notification.Name, for windowController: EditorWindowController) {
        NotificationCenter.default.post(name: name, object: windowController.window)
    }
}
#endif
