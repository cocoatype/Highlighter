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
/// document's image, which can be scrolled and zoomed, its redactions and
/// where its text is, and redacts the text that's clicked or dragged over,
/// with the tool and color picked in the toolbar; more editing is added
/// later in #487.
public final class EditorWindowController: NSWindowController, NSWindowDelegate, ShareItemDelegate, ToolPickerItemDelegate {
    public init(image: NSImage?, redactionList: RedactionList) {
        let cgImage = image?.cgImage(forProposedRect: nil, context: nil, hints: nil)
        let pixelSize = cgImage?.size ?? .zero
        canvasView = EditorCanvasView(image: image, pixelSize: pixelSize, redactionList: redactionList)
        scrollView = CanvasScrollView(
            canvasView: canvasView,
            canvasSize: CanvasScrollView.canvasSize(imageSize: image?.size ?? .zero, pixelSize: pixelSize)
        )
        textDetectionController = TextDetectionController(
            canvas: canvasView,
            autoRedactor: AutoRedactor(canvas: canvasView)
        )

        let contentSize = Self.initialContentSize(for: image)
        let window = NSWindow(
            contentRect: NSRect(origin: .zero, size: contentSize),
            styleMask: [.titled, .closable, .miniaturizable, .resizable],
            backing: .buffered,
            defer: true
        )
        window.contentView = scrollView
        window.toolbarStyle = .unified

        super.init(window: window)
        window.delegate = self
        window.toolbar = makeToolbar()
        // adding the toolbar changes the content's size
        window.setContentSize(contentSize)
        window.center()
        shouldCloseDocument = true

        // this updates the tool picker
        canvasView.onHighlighterToolChange = { [weak window] in
            window?.toolbar?.items.forEach { $0.validate() }
        }

        if let cgImage {
            textDetectionController.detectText(in: DetectableImage(cgImage: cgImage))
        }
    }

    // `close()` isn't called when the user closes the window, but this always is
    public func windowWillClose(_ notification: Notification) {
        textDetectionController.cancelDetection()
    }

    // MARK: Tools

    var highlighterTool: HighlighterTool {
        get { canvasView.highlighterTool }
        set { canvasView.highlighterTool = newValue }
    }

    /// The color of new redactions.
    var color: RGB {
        get { canvasView.color }
        set { canvasView.color = newValue }
    }

    /// Handles a double-tap on an Apple Pencil in Sidecar. AppKit doesn't say which action the user has chosen for this,
    /// so it's always the default one.
    ///
    /// This is here rather than in the canvas because it's sent to the first responder, which might not be the canvas.
    override public func changeMode(with event: NSEvent) {
        canvasView.toggleEraser()
    }

    // MARK: Zooming

    public var canZoomIn: Bool { scrollView.canZoomIn }

    /// Whether the image is zoomed in further than fitting in the window, so it can also be zoomed to fit.
    public var canZoomOut: Bool { scrollView.canZoomOut }

    /// Zooms in to the next of the `ZoomStops`.
    public func zoomIn() { scrollView.zoomIn() }

    /// Zooms out to the previous of the `ZoomStops`, or until the image fits in the window.
    public func zoomOut() { scrollView.zoomOut() }

    public func zoomToFit() { scrollView.zoomToFit() }

    // MARK: Sharing

    var imageDocument: ImageDocument? { document as? ImageDocument }

    // MARK: Boilerplate

    private let canvasView: EditorCanvasView
    private let scrollView: CanvasScrollView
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
