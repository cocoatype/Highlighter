//  Created by Geoff Pado on 11/30/24.
//  Copyright © 2024 Cocoatype, LLC. All rights reserved.

import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

import DesignSystem

struct ColorRenderer {
    /// Scaling every component by the same amount changes only the color's brightness, not its hue or saturation.
    private func darkerColor(for color: RGB) -> RGB {
        RGB(red: color.red * 0.8, green: color.green * 0.8, blue: color.blue * 0.8, alpha: color.alpha)
    }

    func data(for color: RGB) throws -> Data {
        let imageSize = CGSize(width: 24, height: 24)
        let scale = 3 // enough for every display, since the device's scale is only available from UIKit
        guard let context = CGContext(
            data: nil,
            width: Int(imageSize.width) * scale,
            height: Int(imageSize.height) * scale,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )
        else { throw Error.cannotGetImageData }

        context.scaleBy(x: CGFloat(scale), y: CGFloat(scale))
        context.setFillColor(color.cgColor)
        context.setStrokeColor(darkerColor(for: color).cgColor)

        let fillRect = CGRect(origin: .zero, size: imageSize)
        context.fillEllipse(in: fillRect)
        context.strokeEllipse(in: fillRect.insetBy(dx: 0.5, dy: 0.5))

        let data = NSMutableData()
        guard let image = context.makeImage(),
              let destination = CGImageDestination.create(data: data, fileType: .png)
        else { throw Error.cannotGetImageData }

        destination.add(image)
        try destination.finalize()

        return data as Data
    }

    enum Error: Swift.Error {
        case cannotGetImageData
    }
}
