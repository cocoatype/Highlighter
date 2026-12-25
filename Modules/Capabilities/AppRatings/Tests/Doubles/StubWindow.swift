//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

/// A window that reports whether it's visible without being put on screen.
final class StubWindow: NSWindow {
    convenience init(isVisible: Bool) {
        self.init(contentRect: .zero, styleMask: [], backing: .buffered, defer: true)
        isReleasedWhenClosed = false
        stubbedIsVisible = isVisible
    }

    private var stubbedIsVisible = false
    override var isVisible: Bool { stubbedIsVisible }
}
#endif
