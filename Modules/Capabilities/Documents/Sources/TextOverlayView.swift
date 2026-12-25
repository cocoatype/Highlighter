//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

import DesignSystem
import Redactions

/// Highlights the text that can be redacted. It's invisible except while flashing.
///
/// The view draws in image coordinates, so its bounds need to be the size of the image in pixels.
final class TextOverlayView: NSView {
    var redactions = [Redaction]() {
        didSet { needsDisplay = true }
    }

    init() {
        super.init(frame: .zero)
        wantsLayer = true
        alphaValue = 0
    }

    // observations have their origin at the top left
    override var isFlipped: Bool { true }

    override func draw(_ dirtyRect: NSRect) {
        guard let context = NSGraphicsContext.current?.cgContext else { return }

        for redaction in redactions {
            context.setFillColor(NSColor(redaction.rgb).cgColor)
            for case .shape(let shape) in redaction.parts {
                context.addPath(shape.path)
                context.fillPath()
            }
        }
    }

    /// Fades the overlay in and back out, like the Catalyst app does when Reduce Motion is on.
    func flash() {
        let fadeAnimation = CABasicAnimation(keyPath: "opacity")
        fadeAnimation.fromValue = 0
        fadeAnimation.toValue = 0.6
        fadeAnimation.duration = 0.5
        fadeAnimation.timingFunction = CAMediaTimingFunction(name: .easeInEaseOut)
        fadeAnimation.autoreverses = true
        layer?.add(fadeAnimation, forKey: "opacity")
    }

    // MARK: Boilerplate

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
#endif
