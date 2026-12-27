//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics
import Testing

import Brushes
import DesignSystem
import Geometry

@testable import Redactions
@testable import Rendering

/// A black stroke, drawn over white and over black. They're only different where what's underneath shows through.
struct StrokeRender {
    private static let imageSize = CGSize(width: 600, height: 360)

    private let overWhite: PixelReader
    private let overBlack: PixelReader
    private let stampPoints: [CGPoint]
    private let stampSize: CGSize
    private let lineWidth: CGFloat

    init(stroke: TestStroke, lineWidth: CGFloat, scale: CGFloat) throws {
        self.lineWidth = lineWidth
        stampSize = CGSize(width: lineWidth * scale * 2, height: lineWidth * scale)

        var stampPoints = [CGPoint]()
        stroke.cgPath.dashedPath.forEachPoint { stampPoints.append($0) }
        self.stampPoints = stampPoints

        let path = RedactionPath(
            cgPath: stroke.cgPath,
            lineWidth: lineWidth,
            lineCapStyle: .round,
            lineJoinStyle: .round,
            miterLimit: 10,
            flatness: 0.6,
            usesEvenOddFillRule: false
        )
        let redaction = Redaction(rgb: RGB(hex: 0x000000), parts: [.path(path)])
        overWhite = try Self.render(redaction, overGray: 1)
        overBlack = try Self.render(redaction, overGray: 0)
    }

    /// The biggest difference between the two images, from 0 to 255, inside of the stroke's soft edges. This is `nil` if the
    /// stroke is so thin that there isn't a whole pixel there.
    func differenceInsideEdges() throws -> Int? {
        // The brush's edges aren't all equally soft. This is a little inside of what gets filled, so that it
        // doesn't include pixels that are only partly filled.
        // Stamps are drawn from whole images, with any extra space at the right and top, which moves the brush a little.
        let inside = CGRect(
            x: stampSize.width * 0.1 - stampSize.width.rounded(.up) / 2,
            y: stampSize.height.rounded(.up) / 2 - stampSize.height * 0.88,
            width: stampSize.width * 0.75,
            height: stampSize.height * 0.78
        )
        let mask = try mask(coveredBy: inside)
        return allPixels
            .filter { mask[$0.x, $0.y] == .black }
            .map { Int(overWhite[$0.x, $0.y].red) - Int(overBlack[$0.x, $0.y].red) }
            .max()
    }

    /// The number of pixels with any color that aren't touched by a stamp, or by a stamp on its way to the next one.
    func pixelsOutsideStamps() throws -> Int {
        // stamps are drawn from whole images, so they can be up to a pixel larger
        let stamp = CGRect(
            x: stampSize.width.rounded(.up) / -2,
            y: stampSize.height.rounded(.up) / -2,
            width: stampSize.width.rounded(.up),
            height: stampSize.height.rounded(.up)
        )
        let mask = try mask(coveredBy: stamp)
        return allPixels.count { overWhite[$0.x, $0.y] != .white && mask[$0.x, $0.y] == .white }
    }

    /// How different the stroke is from one that's only drawn with stamps, from 0 to 255, on average over the stroke.
    func averageChangeFromStamps() throws -> Double {
        let stampImage = try BrushStampFactory.brushStamp(scaledToHeight: lineWidth, color: CGColor(gray: 0, alpha: 1))
        let context = try Self.context(gray: 1)
        for point in stampPoints {
            let origin = CGPoint(x: point.x - stampImage.size.width / 2, y: point.y - stampImage.size.height / 2)
            context.draw(stampImage, in: CGRect(origin: origin, size: stampImage.size))
        }
        let stampsOnly = try PixelReader(#require(context.makeImage()))

        let changes = allPixels
            .filter { stampsOnly[$0.x, $0.y] != .white || overWhite[$0.x, $0.y] != .white }
            .map { abs(Int(stampsOnly[$0.x, $0.y].red) - Int(overWhite[$0.x, $0.y].red)) }
        return Double(changes.reduce(0, +)) / Double(changes.count)
    }

    private var allPixels: [(x: Int, y: Int)] {
        (0..<Int(Self.imageSize.height)).flatMap { y in (0..<Int(Self.imageSize.width)).map { x in (x, y) } }
    }

    // MARK: Drawing

    /// The area that `rect` covers on its way from each stamp to the next, in black over white.
    private func mask(coveredBy rect: CGRect) throws -> PixelReader {
        let context = try Self.context(gray: 1)
        context.setFillColor(red: 0, green: 0, blue: 0, alpha: 1)
        for (point, nextPoint) in zip(stampPoints, stampPoints.dropFirst()) {
            context.addLines(between: rect.sweptOutline(from: point, to: nextPoint))
            context.fillPath()
        }
        return try PixelReader(#require(context.makeImage()))
    }

    private static func render(_ redaction: Redaction, overGray gray: CGFloat) throws -> PixelReader {
        let image = try #require(context(gray: gray).makeImage())
        return try PixelReader(DataPhotoRenderer().render(image: image, orientation: .up, scale: 1, redactions: [redaction]))
    }

    /// A context that's filled with a shade of gray, with the origin at the top left.
    private static func context(gray: CGFloat) throws -> CGContext {
        let context = try #require(CGContext(
            data: nil,
            width: Int(imageSize.width),
            height: Int(imageSize.height),
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedFirst.rawValue | CGBitmapInfo.byteOrder32Little.rawValue
        ))
        context.setFillColor(red: gray, green: gray, blue: gray, alpha: 1)
        context.fill(CGRect(origin: .zero, size: imageSize))
        context.translateBy(x: 0, y: imageSize.height)
        context.scaleBy(x: 1, y: -1)
        return context
    }
}
