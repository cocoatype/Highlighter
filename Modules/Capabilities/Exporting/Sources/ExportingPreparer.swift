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
            let exportedImage = try await renderer.render(
                image: image,
                orientation: orientation,
                scale: scale,
                redactions: redactions
            )

            let representedURLName = "\(Strings.PhotoEditingExporter.defaultImageName).\(imageType.preferredFilenameExtension ?? "png")"
            let temporaryURL = URL(fileURLWithPath: NSTemporaryDirectory())
                .appendingPathComponent(representedURLName)

            let data: Data?

            switch imageType {
            case .jpeg:
                data = ImageEncoder.data(for: exportedImage, type: .jpeg, compressionQuality: 0.9)
            default:
                data = ImageEncoder.data(for: exportedImage, type: .png)
            }

            guard let data else { throw ExportingError.noDataGenerated }
            try data.write(to: temporaryURL)

            return temporaryURL
        }
    }

    var imageType: UTType {
        asset?.imageType ?? image.imageType ?? .png
    }
}
