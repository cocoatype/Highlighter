//  Created by Geoff Pado on 7/18/22.
//  Copyright © 2022 Cocoatype, LLC. All rights reserved.

import CoreGraphics
import Foundation
import ImageIO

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
        for redaction in redactions {
            for part in redaction.parts {
                try RedactionPartDrawing(part: part, color: redaction.rgb.cgColor, scale: context.ctm.a).draw(in: context)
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
