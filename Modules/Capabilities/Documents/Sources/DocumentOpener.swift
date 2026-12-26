//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import Foundation

/// Opens files in document windows.
@MainActor
protocol DocumentOpener {
    /// Opens the file in a window, or shows an error if it can't be opened.
    func openDocument(at url: URL)
}
#endif
