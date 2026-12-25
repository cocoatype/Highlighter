//  Created by Geoff Pado on 7/12/24.
//  Copyright © 2024 Cocoatype, LLC. All rights reserved.

import Photos
import UniformTypeIdentifiers

import FactoryKit

import Redactions
import Rendering

public struct ExportingPreparer: Sendable {
    private let image: CGImage
    private let orientation: CGImagePropertyOrientation
    private let scale: CGFloat
    private let asset: PHAsset?
    private let redactions: [Redaction]

    /// - Parameters:
    ///   - orientation: How `image` should be rotated to display upright.
    ///   - scale: The number of pixels in the exported image for each pixel in `image`.
    ///   - asset: The asset that `image` came from, if there is one. The image is exported in the same format.
    public init(
        image: CGImage,
        orientation: CGImagePropertyOrientation,
        scale: CGFloat,
        asset: PHAsset?,
        redactions: [Redaction]
    ) {
        self.image = image
        self.orientation = orientation
        self.scale = scale
        self.asset = asset
        self.redactions = redactions
    }

    @Injected(\.renderer) private var renderer
    public var preparedURL: URL {
        get async throws {
            let representedURLName = "\(Strings.PhotoEditingExporter.defaultImageName).\(imageType.preferredFilenameExtension ?? "png")"
            let temporaryURL = URL(fileURLWithPath: NSTemporaryDirectory())
                .appendingPathComponent(representedURLName)

            try await data(as: imageType).write(to: temporaryURL)

            return temporaryURL
        }
    }

    /// The redacted image, upright, with none of the original file's metadata.
    ///
    /// - Parameter type: JPEG, or anything else for a PNG.
    public func data(as type: UTType) async throws -> Data {
        let exportedImage = try await renderer.render(
            image: image,
            orientation: orientation,
            scale: scale,
            redactions: redactions
        )

        let data = switch type {
        case .jpeg: ImageEncoder.data(for: exportedImage, type: .jpeg, compressionQuality: 0.9)
        default: ImageEncoder.data(for: exportedImage, type: .png)
        }

        guard let data else { throw ExportingError.noDataGenerated }
        return data
    }

    var imageType: UTType {
        asset?.imageType ?? image.imageType ?? .png
    }
}
