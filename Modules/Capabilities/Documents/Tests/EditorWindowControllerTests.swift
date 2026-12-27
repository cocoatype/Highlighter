//  Created by Geoff Pado on 11/26/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit
import Testing

import FactoryKit
import FactoryTesting

import Detections
import EditingEngine

@testable import Documents

@MainActor @Suite(.container)
struct EditorWindowControllerTests {
    @Test func smallImagesKeepTheirSize() {
        let image = NSImage(size: NSSize(width: 300, height: 200))

        #expect(EditorWindowController.initialContentSize(for: image) == NSSize(width: 300, height: 200))
    }

    @Test func largeImagesAreScaledToFit() {
        let image = NSImage(size: NSSize(width: 4096, height: 1024))

        #expect(EditorWindowController.initialContentSize(for: image) == NSSize(width: 1024, height: 256))
    }

    @Test func missingImagesUseTheDefaultSize() {
        #expect(EditorWindowController.initialContentSize(for: nil) == NSSize(width: 640, height: 480))
    }

    @Test func theToolbarDoesNotChangeTheContentSize() throws {
        let image = NSImage(size: NSSize(width: 600, height: 400))
        let windowController = EditorWindowController(image: image, redactionList: RedactionList())
        let window = try #require(windowController.window)

        #expect(window.toolbar?.isVisible == true)
        #expect(window.contentLayoutRect.size == NSSize(width: 600, height: 400))
    }

    @Test func zoomingStartsAndEndsFitted() throws {
        Container.shared.textDetector.register { StubTextDetector() }
        let image = try #require(NSImage(data: ImageDocumentTests.pngData(width: 300, height: 200)))
        let windowController = EditorWindowController(image: image, redactionList: RedactionList())
        windowController.window?.layoutIfNeeded()
        #expect(windowController.scrollView.canZoomIn)
        #expect(windowController.scrollView.canZoomOut == false)

        windowController.zoomIn(nil)
        #expect(windowController.scrollView.canZoomOut)
        windowController.zoomOut(nil)
        #expect(windowController.scrollView.canZoomOut == false)

        windowController.zoomIn(nil)
        windowController.zoomIn(nil)
        windowController.zoomToFit(nil)
        #expect(windowController.scrollView.canZoomOut == false)
    }

    @Test func missingImagesCannotZoom() {
        let windowController = EditorWindowController(image: nil, redactionList: RedactionList())
        windowController.window?.layoutIfNeeded()

        #expect(windowController.scrollView.canZoomIn == false)
        #expect(windowController.scrollView.canZoomOut == false)
    }
}
#endif
