//  Created by Geoff Pado on 11/26/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

import DesignSystem
import Detections
import EditingEngine
import Geometry
import Tools

/// The window controller for an editor window. Every editor window is made
/// by an `ImageDocument`, which owns it. For now the window only shows the
/// document's image, its redactions and where its text is, and adds
/// redactions drawn by hand; more editing is added later in #487.
public final class EditorWindowController: NSWindowController, NSWindowDelegate {
    public init(image: NSImage?, redactionList: RedactionList) {
        let cgImage = image?.cgImage(forProposedRect: nil, context: nil, hints: nil)
        canvasView = EditorCanvasView(
            image: image,
            pixelSize: cgImage?.size ?? .zero,
            redactionList: redactionList
        )
        textDetectionController = TextDetectionController(
            canvas: canvasView,
            autoRedactor: AutoRedactor(canvas: canvasView)
        )

        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: Self.initialContentSize(for: image)),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: true
        )
        window.contentView = canvasView
        window.center()

        super.init(window: window)
        window.delegate = self
        shouldCloseDocument = true

        if let cgImage {
            textDetectionController.detectText(in: DetectableImage(cgImage: cgImage))
        }
    }

    // `close()` isn't called when the user closes the window, but this always is
    public func windowWillClose(_ notification: Notification) {
        textDetectionController.cancelDetection()
    }

    // MARK: Tools

    /// What drags on the image do.
    public var highlighterTool: HighlighterTool {
        get { canvasView.highlighterTool }
        set { canvasView.highlighterTool = newValue }
    }

    /// The color of new redactions.
    public var color: RGB {
        get { canvasView.color }
        set { canvasView.color = newValue }
    }

    // MARK: Boilerplate

    private let canvasView: EditorCanvasView
    private let textDetectionController: TextDetectionController

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    static let maximumInitialContentSize = NSSize(width: 1024, height: 768)
    private static let defaultContentSize = NSSize(width: 640, height: 480)

    /// The image's size, scaled down to fit the maximum initial size.
    static func initialContentSize(for image: NSImage?) -> NSSize {
        guard let size = image?.size, size.width > 0, size.height > 0 else {
            return defaultContentSize
        }

        let scale = min(
            1,
            maximumInitialContentSize.width / size.width,
            maximumInitialContentSize.height / size.height
        )
        return NSSize(width: (size.width * scale).rounded(), height: (size.height * scale).rounded())
    }
}
#endif
