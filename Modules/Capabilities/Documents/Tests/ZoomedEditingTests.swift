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
import Geometry
import Logging
import LoggingDoubles
import Redactions

@testable import Documents

/// The image is 400 by 200, and has one word in its bottom left quarter.
@MainActor @Suite(.container)
struct ZoomedEditingTests {
    private static let wordBounds = CGRect(x: 0, y: 100, width: 200, height: 100)
    private let editor: TestEditor
    private let scrollView: CanvasScrollView

    init() async throws {
        Container.shared.defaults.register { @MainActor in StubDefaultsProvider() }
        Container.shared.logger.register { StubLogger() }
        Container.shared.textDetector.register { StubTextDetector() }

        let image = try #require(NSImage(data: ImageDocumentTests.pngData(width: 400, height: 200)))
        let windowController = EditorWindowController(image: image, redactionList: RedactionList())
        editor = try TestEditor(windowController)
        scrollView = windowController.scrollView

        editor.canvas.textObservations = []
        editor.canvas.recognizedTextObservations = try await StubTextDetector()
            .recognizeText(in: DetectableImage.blank(width: 400, height: 200))
        await editor.canvas.redactableCharacterObservationsUpdated()
    }

    @Test(arguments: [1.5, 4, 30] as [CGFloat])
    func clicksLandOnThePixelUnderThePointer(magnification: CGFloat) throws {
        // the word's top right corner is in the middle of the window
        zoom(to: magnification, centeredOn: CGPoint(x: 200, y: 100))

        click(imagePoint: CGPoint(x: 201, y: 101))
        click(imagePoint: CGPoint(x: 199, y: 99))
        #expect(editor.redactionList.redactions.isEmpty)

        click(imagePoint: CGPoint(x: 199, y: 101))
        #expect(redactedAreas == [Self.wordBounds])
    }

    @Test(arguments: [1.5, 4, 30] as [CGFloat])
    func dragsFollowThePointer(magnification: CGFloat) throws {
        zoom(to: magnification, centeredOn: CGPoint(x: 260, y: 80))
        editor.canvas.highlighterTool = .manual

        let start = windowPoint(of: CGPoint(x: 258, y: 80))
        let end = windowPoint(of: CGPoint(x: 262, y: 80))
        editor.mouseDown(atWindowPoint: start)
        editor.mouseDragged(toWindowPoint: end)
        editor.mouseUp(atWindowPoint: end)

        let part = try #require(editor.redactionList.redactions.first?.parts.first)
        guard case .path(let path) = part else {
            Issue.record("Expected a path")
            return
        }
        let bounds = path.cgPath.boundingBoxOfPath
        #expect(abs(bounds.minX - 258) < 0.1)
        #expect(abs(bounds.maxX - 262) < 0.1)
        #expect(abs(bounds.midY - 80) < 0.1)
    }

    @Test(arguments: [1.5, 4, 30] as [CGFloat])
    func textOverlayStaysOnTheText(magnification: CGFloat) {
        zoom(to: magnification, centeredOn: CGPoint(x: 150, y: 120))

        let overlayFrame = editor.canvas.textOverlayView.convert(Self.wordBounds, to: nil)

        let topLeft = windowPoint(of: CGPoint(x: Self.wordBounds.minX, y: Self.wordBounds.minY))
        let bottomRight = windowPoint(of: CGPoint(x: Self.wordBounds.maxX, y: Self.wordBounds.maxY))
        #expect(abs(overlayFrame.minX - topLeft.x) < 0.1)
        #expect(abs(overlayFrame.maxY - topLeft.y) < 0.1)
        #expect(abs(overlayFrame.maxX - bottomRight.x) < 0.1)
        #expect(abs(overlayFrame.minY - bottomRight.y) < 0.1)
    }

    // MARK: Helpers

    private func zoom(to magnification: CGFloat, centeredOn imagePoint: CGPoint) {
        scrollView.magnification = magnification
        // the canvas's origin is at the bottom left, and the image's is at the top left
        let visibleSize = scrollView.contentView.bounds.size
        scrollView.contentView.scroll(to: CGPoint(
            x: imagePoint.x - visibleSize.width / 2,
            y: 200 - imagePoint.y - visibleSize.height / 2
        ))
        scrollView.reflectScrolledClipView(scrollView.contentView)
        scrollView.window?.layoutIfNeeded()
        #expect(scrollView.magnification == magnification)
    }

    /// Where a pixel of the image is in the window, worked out only from how far the canvas is scrolled and zoomed.
    private func windowPoint(of imagePoint: CGPoint) -> CGPoint {
        let visibleRect = scrollView.contentView.bounds
        return CGPoint(
            x: (imagePoint.x - visibleRect.minX) * scrollView.magnification,
            y: (200 - imagePoint.y - visibleRect.minY) * scrollView.magnification
        )
    }

    private func click(imagePoint: CGPoint) {
        let point = windowPoint(of: imagePoint)
        #expect(scrollView.hitTest(point) === editor.canvas.strokeView)
        editor.mouseDown(atWindowPoint: point)
        editor.mouseUp(atWindowPoint: point)
    }

    private var redactedAreas: [CGRect] {
        editor.redactionList.redactions.flatMap(\.parts).compactMap { part in
            guard case .shape(let shape) = part else { return nil }
            return shape.boundingBox
        }
    }
}
#endif
