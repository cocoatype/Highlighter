//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics

import Brushes
import Geometry
import Redactions

/// Draws one part of a redaction as it appears in exported images.
///
/// This draws in image coordinates, in a context with its origin at the top left.
public struct RedactionPartDrawing {
    /// The area that this draws in, including the ends of the brush.
    public let bounds: CGRect

    /// - Parameter scale: The scale to make the brush images for the ends of a shape at. Images are exported at 1.
    public init(part: RedactionPart, color: CGColor, scale: CGFloat) throws {
        self.color = color

        switch part {
        case .shape(let shape):
            let normalizedShape = shape.ggImage
            let (startImage, endImage) = try BrushStampFactory.brushImages(for: normalizedShape, color: color, scale: scale)
            let start = BrushEnd(
                image: startImage,
                transform: CGAffineTransform(translationX: normalizedShape.topLeft.x, y: normalizedShape.topLeft.y)
                    .rotated(by: normalizedShape.angle)
                    .translatedBy(x: -(startImage.size.width - 1), y: 0)
            )
            let end = BrushEnd(
                image: endImage,
                transform: CGAffineTransform(translationX: normalizedShape.topRight.x, y: normalizedShape.topRight.y)
                    .rotated(by: normalizedShape.angle)
                    .translatedBy(x: -1, y: 0)
            )

            content = .shape(normalizedShape, ends: [start, end])
            bounds = normalizedShape.boundingBox.union(start.bounds).union(end.bounds)
        case .path(let path):
            let stampImage = try BrushStampFactory.brushStamp(scaledToHeight: path.lineWidth, color: color)

            content = .path(path, stampImage: stampImage)
            bounds = path.cgPath.boundingBoxOfPath
                .insetBy(dx: stampImage.size.width * -0.5, dy: stampImage.size.height * -0.5)
        }
    }

    public func draw(in context: CGContext) {
        switch content {
        case let .shape(shape, ends):
            context.setFillColor(color)
            context.addPath(shape.path)
            context.fillPath()

            for end in ends {
                context.saveGState()
                context.concatenate(end.transform)
                context.draw(end.image, in: CGRect(origin: .zero, size: end.image.size))
                context.restoreGState()
            }
        case let .path(path, stampImage):
            path.cgPath.dashedPath.forEachPoint { point in
                context.saveGState()
                defer { context.restoreGState() }

                context.translateBy(x: stampImage.size.width * -0.5, y: stampImage.size.height * -0.5)
                context.draw(stampImage, in: CGRect(origin: point, size: stampImage.size))
            }
        }
    }

    private enum Content {
        case shape(Shape, ends: [BrushEnd])
        case path(RedactionPath, stampImage: CGImage)
    }

    private struct BrushEnd {
        let image: CGImage
        let transform: CGAffineTransform

        var bounds: CGRect { CGRect(origin: .zero, size: image.size).applying(transform) }
    }

    private let color: CGColor
    private let content: Content
}
