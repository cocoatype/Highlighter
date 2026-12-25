//  Created by Geoff Pado on 12/8/24.
//  Copyright © 2024 Cocoatype, LLC. All rights reserved.

#if canImport(UIKit)
import Foundation
import Redactions

public enum Exporting {
    /// - Parameter preparedURL: A file written by `ExportingPreparer`, which is always upright.
    public static func outputFactory(preparedURL: URL, redactions: [Redaction]) -> any OutputFactory {
        return PhotoOutputFactory(preparedURL: preparedURL, redactions: redactions)
    }
}
#endif
