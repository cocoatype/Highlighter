//  Created by Geoff Pado on 12/12/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import Foundation
import os

import MainMenu

public final class SpyWebsiteOpener: WebsiteOpener {
    public init() {}

    private let _openedURLs = OSAllocatedUnfairLock(initialState: [URL]())
    public var openedURLs: [URL] {
        _openedURLs.withLock { $0 }
    }

    public func open(_ url: URL) {
        _openedURLs.withLock { $0.append(url) }
    }
}
#endif
