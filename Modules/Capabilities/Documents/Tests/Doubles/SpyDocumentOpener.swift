//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import Foundation

@testable import Documents

final class SpyDocumentOpener: DocumentOpener {
    private(set) var openedURLs = [URL]()

    func openDocument(at url: URL) {
        openedURLs.append(url)
    }
}
#endif
