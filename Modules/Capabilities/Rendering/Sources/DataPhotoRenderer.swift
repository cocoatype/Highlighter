//  Created by Geoff Pado on 7/18/22.
//  Copyright © 2022 Cocoatype, LLC. All rights reserved.

import CoreGraphics
import Foundation
import ImageIO

import Brushes
import DesignSystem
import Geometry
import Redactions

struct DataPhotoRenderer: PhotoRenderer {
    func render(
        image: CGImage,
        orientation: CGImagePropertyOrientation,
        scale: CGFloat,
        redactions: [Redaction]
    ) throws -> CGImage {
        try render(
            sourceImage: image,
            redactions: redactions,
            context: createImageContext(size: image.size, scale: scale),
            orientation: orientation,
            flipped: true
        )
    }

    func render(
        imageSource: CGImageSource,
        redactions: [Redaction]
    ) throws -> CGImage {
        guard let sourceImage = imageSource.image
        else { throw PhotoRenderError.noCGImage }

        return try render(
            image: sourceImage,
            orientation: imageSource.imageOrientation ?? .up,
            scale: 1,
            redactions: redactions
        )
    }

    /// A bitmap context of `size` points at `scale`, with its origin at the top left, matching the context made by
    /// `UIGraphicsBeginImageContextWithOptions`.
    ///
    /// The color space is device RGB, like UIKit's. Using sRGB draws the same pixels, but changes the exported files.
    func createImageContext(
        size: CGSize,
        scale: CGFloat
    ) throws -> CGContext {
        let pixelWidth = Int((size.width * scale).rounded(.up))
        let pixelHeight = Int((size.height * scale).rounded(.up))

        guard let context = CGContext(
            data: nil,
            width: pixelWidth,
            height: pixelHeight,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
        )
        else { throw PhotoRenderError.noCurrentGraphicsContext }

        context.translateBy(x: 0, y: CGFloat(pixelHeight))
        context.scaleBy(x: scale, y: -scale)
        return context
    }

    #warning("#62: Simplify this method")
    // swiftlint:disable:next function_body_length
    private func render(
        sourceImage: CGImage,
        redactions: [Redaction],
        context: CGContext,
        orientation: CGImagePropertyOrientation,
        flipped: Bool
    ) throws -> CGImage {
        let imageSize = sourceImage.size
        var tileRect = CGRect.zero
        tileRect.size.width = imageSize.width
        tileRect.size.height = floor(CGFloat(Self.tileTotalPixels) / CGFloat(imageSize.width))

        let remainder = imageSize.height.truncatingRemainder(dividingBy: tileRect.height)
        let baseIterationCount = Int(imageSize.height / tileRect.height)
        let iterationCount = (remainder > 1) ? baseIterationCount + 1 : baseIterationCount

        let overlappingTileRect = CGRect(x: tileRect.minX, y: tileRect.minY, width: tileRect.width, height: tileRect.height + Self.seamOverlap)

        // draw tiles of source image
        context.saveGState()

        let translateTransform = CGAffineTransform(translationX: imageSize.width / 2, y: imageSize.height / 2)
        context.concatenate(translateTransform)

        let rotateTransform = CGAffineTransform(rotationAngle: orientation.rotationAngle)
        context.concatenate(rotateTransform)

        let untranslateTransform = CGAffineTransform(translationX: imageSize.width / -2, y: imageSize.height / -2)
        context.concatenate(untranslateTransform)

        if flipped {
            let flipTransform = CGAffineTransform(scaleX: 1, y: -1).translatedBy(x: 0, y: imageSize.height * -1)
            context.concatenate(flipTransform)
        }

        for y in 0..<iterationCount {
            try autoreleasepool {
                var currentTileRect = overlappingTileRect
                currentTileRect.origin.y = CGFloat(y) * (tileRect.size.height + Self.seamOverlap)

                if y == iterationCount - 1 && remainder > 0 {
                    let diffY = currentTileRect.maxY - imageSize.height
                    currentTileRect.size.height -= diffY
                }

                guard let imageRef = sourceImage.cropping(to: currentTileRect) else {
                    throw PhotoRenderError.noCGImage
                }

                context.draw(imageRef, in: currentTileRect)
            }
        }

        context.restoreGState()

        // draw redactions
        let drawings = redactions.flatMap { redaction -> [(part: RedactionPart, color: CGColor)] in
            return redaction.parts
                .map { (part: $0, color: redaction.rgb.cgColor) }
        }

        try drawings.forEach { drawing in
            let (part, color) = drawing
            switch part {
            case .shape(let shape):
                let normalizedShape = shape.ggImage
                let (startImage, endImage) = try BrushStampFactory.brushImages(for: normalizedShape, color: color, scale: context.ctm.a)

                context.setFillColor(color)
                context.addPath(normalizedShape.path)
                context.fillPath()

                context.saveGState()
                context.translateBy(x: normalizedShape.topLeft.x, y: normalizedShape.topLeft.y)
                context.rotate(by: normalizedShape.angle)
                context.translateBy(x: -(startImage.size.width - 1), y: 0)
                context.draw(startImage, in: CGRect(origin: .zero, size: startImage.size))
                context.restoreGState()

                context.saveGState()
                context.translateBy(x: normalizedShape.topRight.x, y: normalizedShape.topRight.y)
                context.rotate(by: normalizedShape.angle)
                context.translateBy(x: -1, y: 0)
                context.draw(endImage, in: CGRect(origin: .zero, size: endImage.size))
                context.restoreGState()
            case .path(let path):
                let stampImage = try BrushStampFactory.brushStamp(scaledToHeight: path.lineWidth, color: color)
                let dashedPath = path.cgPath.dashedPath
                dashedPath.forEachPoint { point in
                    context.saveGState()
                    defer { context.restoreGState() }

                    context.translateBy(x: stampImage.size.width * -0.5, y: stampImage.size.height * -0.5)
                    context.draw(stampImage, in: CGRect(origin: point, size: stampImage.size))
                }
            }
        }

        guard let image = context.makeImage() else { throw PhotoRenderError.noResultImage }
        return image
    }

    // MARK: Boilerplate

    private static let bytesPerMB = 1024 * 1024
    private static let bytesPerPixel = 4
    private static let pixelsPerMB = bytesPerMB / bytesPerPixel
    private static let seamOverlap = CGFloat(2)
    private static let sourceImageTileSizeMB = 120
    private static let tileTotalPixels = sourceImageTileSizeMB * pixelsPerMB
}
