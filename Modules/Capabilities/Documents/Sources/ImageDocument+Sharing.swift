//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import Foundation
import UniformTypeIdentifiers

import FactoryKit

import ErrorHandling

extension ImageDocument {
    /// Provides the redacted image, or `nil` if there's no image.
    ///
    /// The image is only rendered when it's needed, with the redactions from when this was called. It's provided as data
    /// rather than as a file, so there's no temporary file to clean up, or to be shared by several windows.
    func makeSharingItemProvider() -> NSItemProvider? {
        guard let exportingPreparer else { return nil }
        let type = isFileTypeWritable ? fileType.flatMap(UTType.init) ?? .png : .png

        let itemProvider = NSItemProvider()
        // the original file's name could say what was redacted
        itemProvider.suggestedName = Strings.ImageDocument.sharedImageName
        itemProvider.registerDataRepresentation(forTypeIdentifier: type.identifier, visibility: .all) { completion in
            let progress = Progress(totalUnitCount: 1)
            let task = Task {
                do {
                    let data = try await exportingPreparer.data(as: type)
                    progress.completedUnitCount = 1
                    completion(data, nil)
                } catch {
                    Container.shared.errorHandler().log(error, module: "Documents", type: "ImageDocument")
                    completion(nil, error)
                }
            }
            progress.cancellationHandler = { task.cancel() }
            return progress
        }
        return itemProvider
    }
}
#endif
