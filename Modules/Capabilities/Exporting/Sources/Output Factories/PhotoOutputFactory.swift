//  Created by Geoff Pado on 7/12/24.
//  Copyright © 2024 Cocoatype, LLC. All rights reserved.

// The output needs `SaveActivityAdjustmentData`, which native macOS can't write.
#if canImport(UIKit)
import ImageIO
import Photos
import UniformTypeIdentifiers

import FactoryKit

import ErrorHandling
import Redactions

final class PhotoOutputFactory: OutputFactory {
    /// A file written by `ExportingPreparer`, which is always upright.
    private let preparedURL: URL
    private let redactions: [Redaction]

    init(preparedURL: URL, redactions: [Redaction]) {
        self.preparedURL = preparedURL
        self.redactions = redactions
    }

    func output(from input: PHContentEditingInput) throws -> PHContentEditingOutput {
        let output = PHContentEditingOutput(contentEditingInput: input)
        guard let formatVersion = Bundle.main.infoDictionary?["CFBundleVersion"] as? String else { throw ExportingError.missingBundleVersion }
        let data = try JSONEncoder().encode(SaveActivityAdjustmentData(redactions: redactions))
        output.adjustmentData = PHAdjustmentData(formatIdentifier: SaveActivityAdjustmentData.formatIdentifier, formatVersion: formatVersion, data: data)
        let (renderedContentURL, renderType) = output.renderingInformation

        try Self.renderedData(from: preparedURL, type: renderType).write(to: renderedContentURL)
        return output
    }

    /// Encodes the prepared image as `type`, or as a JPEG if `type` isn't one that Photos is expected to ask for.
    static func renderedData(from preparedURL: URL, type: UTType) throws -> Data {
        guard let source = CGImageSourceCreateWithURL(preparedURL as CFURL, nil),
              let image = CGImageSourceCreateImageAtIndex(source, 0, nil)
        else { throw ExportingError.failedImageDecode }

        let data: Data?
        switch type {
        case .heic:
            data = ImageEncoder.data(for: image, type: .heic)
        case .jpeg:
            data = ImageEncoder.data(for: image, type: .jpeg, compressionQuality: 0.75)
        default:
            Container.shared.errorHandler()
                .log(ExportingError.unexpectedEncodeType(type.identifier), module: "Exporting", type: "PhotoOutputFactory")
            data = ImageEncoder.data(for: image, type: .jpeg, compressionQuality: 0.75)
        }

        guard let data else { throw ExportingError.failedImageEncode }
        return data
    }
}
#endif
