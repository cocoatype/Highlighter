//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

struct DocumentControllerOpener: DocumentOpener {
    func openDocument(at url: URL) {
        let documentController = NSDocumentController.shared
        documentController.openDocument(withContentsOf: url, display: true) { _, _, error in
            guard let error else { return }
            documentController.presentError(error)
        }
    }
}
#endif
