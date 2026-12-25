//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import ImageIO
import UniformTypeIdentifiers

/// Encodes images with ImageIO, matching what `UIImage` writes.
///
/// JPEGs and HEICs are identical to UIKit's. PNGs have the same pixels and metadata, but are compressed differently.
enum ImageEncoder {
    /// - Parameter compressionQuality: From 0 to 1, or `nil` for the type's default. Lossless types ignore it.
    static func data(
        for image: CGImage,
        type: UTType,
        compressionQuality: Double? = nil
    ) -> Data? {
        let data = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(data, type.identifier as CFString, 1, nil)
        else { return nil }

        var properties: [CFString: Any] = [
            kCGImagePropertyDPIHeight: 72,
            kCGImagePropertyDPIWidth: 72,
            kCGImagePropertyOrientation: CGImagePropertyOrientation.up.rawValue,
        ]
        properties[kCGImageDestinationLossyCompressionQuality] = compressionQuality

        CGImageDestinationAddImage(destination, image, properties as CFDictionary)
        guard CGImageDestinationFinalize(destination) else { return nil }
        return data as Data
    }
}
