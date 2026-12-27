//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import QuartzCore

import FactoryKit

import DesignSystem
import ErrorHandling
import Redactions
import Rendering

/// Shows one part of a redaction as it appears in exported images.
///
/// The layer is laid out in image coordinates. Its contents have one pixel for each pixel of the image, like an export
/// does, so that zooming scales both of them in the same way.
///
/// `RedactionPathLayer`, which the other apps use, draws manual strokes offset from where they're exported (#743). This
/// shares its drawing with `PhotoRenderer` instead.
final class RedactionPartLayer: CALayer {
    init(part: RedactionPart, rgb: RGB) throws {
        drawing = try RedactionPartDrawing(part: part, color: rgb.cgColor, scale: 1)
        super.init()

        contentsScale = 1
        frame = drawing.bounds.integral
        setNeedsDisplay()
    }

    override init(layer: Any) {
        guard let partLayer = layer as? RedactionPartLayer else {
            Container.shared.errorHandler()
                .crash("Tried to copy something that was not a RedactionPartLayer")
        }

        drawing = partLayer.drawing
        super.init(layer: layer)
    }

    override func draw(in context: CGContext) {
        context.translateBy(x: -frame.minX, y: -frame.minY)
        drawing.draw(in: context)
    }

    // MARK: Boilerplate

    private let drawing: RedactionPartDrawing

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
}
#endif
