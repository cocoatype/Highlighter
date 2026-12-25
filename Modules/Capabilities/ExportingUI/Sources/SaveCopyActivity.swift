//  Created by Geoff Pado on 7/1/24.
//  Copyright © 2024 Cocoatype, LLC. All rights reserved.

import UIKit

import FactoryKit

import ErrorHandling
import Exporting

// UIActivity isn't annotated for concurrency, but UIKit only calls it on the main thread, and the export task below
// hops back to the main actor before touching it again.
final class SaveCopyActivity: UIActivity, @unchecked Sendable {
    override var activityType: UIActivity.ActivityType? {
        .saveCopyActivity
    }

    override var activityTitle: String? {
        Strings.SaveCopyActivity.title
    }

    override var activityImage: UIImage? {
        ExportingUIAsset.saveCopy.image
    }

    override func canPerform(withActivityItems activityItems: [Any]) -> Bool {
        return activityItems.count == 1 && activityItems.first is URL
    }

    private var activityURL: URL?
    override func prepare(withActivityItems activityItems: [Any]) {
        activityURL = activityItems.first as? URL
    }

    @Injected(\.errorHandler) private var errorHandler
    override func perform() {
        guard let activityURL else {
            return errorHandler.log(ExportingUIError.noActivityURL,
                                    module: "Exporting",
                                    type: "SaveCopyActivity")
        }

        Task { @MainActor [weak self] in
            guard let self else { return }
            do {
                try await CopyExporter(preparedURL: activityURL).export()
                activityDidFinish(true)
            } catch {
                errorHandler.log(error,
                                 module: "Exporting",
                                 type: "SaveCopyActivity")
                activityDidFinish(false)
            }
        }
    }
}
