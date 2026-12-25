//  Created by Geoff Pado on 11/26/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit
import Testing

import FactoryKit
import FactoryTesting

import Detections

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

    @Test func zoomingStartsAndEndsFitted() throws {
        Container.shared.textDetector.register { StubTextDetector() }
        let image = try #require(NSImage(data: ImageDocumentTests.pngData(width: 300, height: 200)))
        let windowController = EditorWindowController(image: image)
        windowController.window?.layoutIfNeeded()
        #expect(windowController.canZoomIn)
        #expect(windowController.canZoomOut == false)

        windowController.zoomIn()
        #expect(windowController.canZoomOut)
        windowController.zoomOut()
        #expect(windowController.canZoomOut == false)

        windowController.zoomIn()
        windowController.zoomIn()
        windowController.zoomToFit()
        #expect(windowController.canZoomOut == false)
    }

    @Test func missingImagesCannotZoom() {
        let windowController = EditorWindowController(image: nil)
        windowController.window?.layoutIfNeeded()

        #expect(windowController.canZoomIn == false)
        #expect(windowController.canZoomOut == false)
    }
}
#endif
