//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit
import Testing

import EditingEngine

@testable import Documents

/// A canvas in a window, showing a 400 by 200 image, that sends itself mouse events.
@MainActor
struct TestEditor {
    static let imageSize = CGSize(width: 400, height: 200)

    let redactionList: RedactionList
    let canvas: EditorCanvasView
    private let window: NSWindow

    init(canvasSize: CGSize = Self.imageSize) {
        redactionList = RedactionList()
        canvas = EditorCanvasView(
            image: NSImage(size: Self.imageSize),
            pixelSize: Self.imageSize,
            redactionList: redactionList
        )
        window = NSWindow(
            contentRect: CGRect(origin: .zero, size: canvasSize),
            styleMask: .borderless,
            backing: .buffered,
            defer: false
        )
        canvas.wantsLayer = true
        window.contentView = canvas
        window.displayIfNeeded()
        CATransaction.flush()
    }

    /// Sends mouse events to the canvas in the window controller's window.
    init(_ windowController: EditorWindowController) throws {
        window = try #require(windowController.window)
        canvas = try #require((window.contentView as? NSScrollView)?.documentView as? EditorCanvasView)
        redactionList = canvas.redactionList
        window.layoutIfNeeded()
    }

    // MARK: Mouse Events

    /// Drags through points that are in image coordinates, or clicks if there's only one.
    func drag(_ points: [CGPoint]) {
        guard let start = points.first, let end = points.last else { return }
        mouseDown(at: start)
        points.dropFirst().forEach(mouseDragged(to:))
        mouseUp(at: end)
    }

    func mouseDown(at point: CGPoint) {
        mouseDown(atWindowPoint: windowPoint(of: point))
    }

    func mouseDragged(to point: CGPoint) {
        mouseDragged(toWindowPoint: windowPoint(of: point))
    }

    func mouseUp(at point: CGPoint) {
        mouseUp(atWindowPoint: windowPoint(of: point))
    }

    private func windowPoint(of imagePoint: CGPoint) -> CGPoint {
        canvas.imageSpaceView.convert(imagePoint, to: nil)
    }

    func mouseDown(atWindowPoint point: CGPoint) {
        canvas.strokeView.mouseDown(with: event(.leftMouseDown, at: point))
    }

    func mouseDragged(toWindowPoint point: CGPoint) {
        canvas.strokeView.mouseDragged(with: event(.leftMouseDragged, at: point))
    }

    func mouseUp(atWindowPoint point: CGPoint) {
        canvas.strokeView.mouseUp(with: event(.leftMouseUp, at: point))
    }

    private func event(_ type: NSEvent.EventType, at point: CGPoint) -> NSEvent {
        guard let event = NSEvent.mouseEvent(
            with: type,
            location: point,
            modifierFlags: [],
            timestamp: 0,
            windowNumber: window.windowNumber,
            context: nil,
            eventNumber: 0,
            clickCount: 1,
            pressure: 1
        ) else { preconditionFailure("Unable to make a mouse event") }
        return event
    }
}
#endif
