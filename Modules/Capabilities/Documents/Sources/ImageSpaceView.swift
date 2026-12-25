//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

/// Contains the views that are laid out and drawn in image coordinates: pixels, with the origin at the top left.
///
/// The canvas gives this view the frame that the image is displayed in, and AppKit scales everything inside to match.
final class ImageSpaceView: NSView {
    init(pixelSize: CGSize) {
        self.pixelSize = pixelSize
        super.init(frame: CGRect(origin: .zero, size: pixelSize))
        wantsLayer = true
        // the space inside is always the size of the image
        autoresizesSubviews = false
    }

    override var isFlipped: Bool { true }

    /// Adds a view that covers the whole image.
    func addOverlay(_ view: NSView) {
        view.frame = CGRect(origin: .zero, size: pixelSize)
        addSubview(view)
    }

    func display(in frame: CGRect) {
        self.frame = frame
        setBoundsSize(pixelSize)
    }

    // MARK: Boilerplate

    private let pixelSize: CGSize

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
#endif
