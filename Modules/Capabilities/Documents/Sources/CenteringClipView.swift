//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

/// Centers the document view when it's smaller than the clip view, rather than putting it in a corner.
final class CenteringClipView: NSClipView {
    override func constrainBoundsRect(_ proposedBounds: NSRect) -> NSRect {
        var constrainedBounds = super.constrainBoundsRect(proposedBounds)
        guard let documentFrame = documentView?.frame else { return constrainedBounds }

        if documentFrame.width < constrainedBounds.width {
            constrainedBounds.origin.x = documentFrame.midX - constrainedBounds.width / 2
        }
        if documentFrame.height < constrainedBounds.height {
            constrainedBounds.origin.y = documentFrame.midY - constrainedBounds.height / 2
        }
        return constrainedBounds
    }
}
#endif
