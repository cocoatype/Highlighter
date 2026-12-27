//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

/// A window that says it's visible without being put on screen.
final class StubVisibleWindow: NSWindow {
    convenience init() {
        self.init(contentRect: .zero, styleMask: [], backing: .buffered, defer: true)
        isReleasedWhenClosed = false
    }

    override var isVisible: Bool { true }
}
#endif
