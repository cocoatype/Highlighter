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
import MainMenu

@testable import Documents

@MainActor @Suite(.container)
struct ZoomItemGroupTests {
    private let windowController: EditorWindowController
    private let group: ZoomItemGroup

    init() throws {
        Container.shared.defaults.register { @MainActor in StubDefaultsProvider() }
        Container.shared.logger.register { StubLogger() }
        Container.shared.textDetector.register { StubTextDetector() }

        let image = try #require(NSImage(data: ImageDocumentTests.pngData(width: 400, height: 200)))
        windowController = EditorWindowController(image: image, redactionList: RedactionList())
        windowController.window?.layoutIfNeeded()
        let items = try #require(windowController.window?.toolbar?.items)
        group = try #require(items.compactMap { $0 as? ZoomItemGroup }.first)
    }

    @Test func clickingTheItemsZooms() throws {
        let scrollView = windowController.scrollView
        #expect(group.subitems.map(\.label) == ["Zoom Out", "Zoom In"])
        #expect(scrollView.magnification == 1)

        try click(group.subitems[1])
        #expect(scrollView.magnification == 1.5)
        try click(group.subitems[1])
        #expect(scrollView.magnification == 2)
        try click(group.subitems[0])
        #expect(scrollView.magnification == 1.5)
    }

    @Test func itemsAreDisabledWhenTheyWouldNotDoAnything() {
        // the image starts out fitted
        #expect(enabledStates == [false, true])

        windowController.zoomIn(nil)
        #expect(enabledStates == [true, true])

        windowController.scrollView.magnification = 30
        #expect(enabledStates == [true, false])
    }

    @Test func menuItemsAreDisabledWhenTheyWouldNotDoAnything() {
        #expect(isMenuItemEnabled(#selector((any ZoomMenuActions).zoomIn(_:))))
        #expect(isMenuItemEnabled(#selector((any ZoomMenuActions).zoomOut(_:))) == false)
        #expect(isMenuItemEnabled(#selector((any ZoomMenuActions).zoomToFit(_:))) == false)

        windowController.scrollView.magnification = 30
        #expect(isMenuItemEnabled(#selector((any ZoomMenuActions).zoomIn(_:))) == false)
        #expect(isMenuItemEnabled(#selector((any ZoomMenuActions).zoomOut(_:))))
        #expect(isMenuItemEnabled(#selector((any ZoomMenuActions).zoomToFit(_:))))
    }

    // the menu's items don't have a target
    @Test func menuItemsReachTheWindowController() throws {
        let window = try #require(windowController.window)

        #expect(window.nextResponder === windowController)
    }

    // MARK: Helpers

    private var enabledStates: [Bool] {
        group.validate()
        return group.subitems.map(\.isEnabled)
    }

    private func isMenuItemEnabled(_ action: Selector) -> Bool {
        let menu = NSMenu()
        let item = menu.addItem(withTitle: "", action: action, keyEquivalent: "")
        item.target = windowController
        menu.update()
        return item.isEnabled
    }

    private func click(_ item: NSToolbarItem) throws {
        let action = try #require(item.action)
        #expect(NSApplication.shared.sendAction(action, to: item.target, from: item))
    }
}
#endif
