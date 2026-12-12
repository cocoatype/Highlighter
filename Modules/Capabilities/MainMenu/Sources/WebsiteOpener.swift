//  Created by Geoff Pado on 12/12/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

/// Opens a page of the Black Highlighter website in the user's browser.
public protocol WebsiteOpener: Sendable {
    func open(_ url: URL)
}

struct WorkspaceWebsiteOpener: WebsiteOpener {
    func open(_ url: URL) {
        NSWorkspace.shared.open(url)
    }
}
#endif
