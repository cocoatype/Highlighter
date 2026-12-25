//  Created by Geoff Pado on 7/12/24.
//  Copyright © 2024 Cocoatype, LLC. All rights reserved.

import Photos
import UIKit
import UniformTypeIdentifiers

import FactoryKit

import Redactions
import Rendering

public struct ExportingPreparer: Sendable {
    private let image: UIImage
    private let asset: PHAsset?
    private let redactions: [Redaction]

    public init(image: UIImage, asset: PHAsset?, redactions: [Redaction]) {
        self.image = image
        self.asset = asset
        self.redactions = redactions
    }

    @Injected(\.renderer) private var renderer
    public var preparedURL: URL {
        get async throws {
            guard let sourceImage = image.cgImage
            else { throw PhotoRenderError.noCGImage }

            let exportedImage = try await UIImage(
                cgImage: renderer.render(
                    image: sourceImage,
                    orientation: image.imageOrientation.cgImageOrientation,
                    scale: image.scale,
                    redactions: redactions
                )
            )

            let representedURLName = "\(Strings.PhotoEditingExporter.defaultImageName).\(imageType.preferredFilenameExtension ?? "png")"
            let temporaryURL = URL(fileURLWithPath: NSTemporaryDirectory())
                .appendingPathComponent(representedURLName)

            let data: Data?

            switch imageType {
            case .jpeg:
                data = exportedImage.jpegData(compressionQuality: 0.9)
            default:
                data = exportedImage.pngData()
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
