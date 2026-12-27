//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import Redactions

extension Redaction {
    /// The path of the redaction's only part, if it's a stroke.
    var strokePath: RedactionPath? {
        guard case .path(let path) = parts.first, parts.count == 1 else { return nil }
        return path
    }
}
#endif
