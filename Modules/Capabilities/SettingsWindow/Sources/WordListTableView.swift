//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

/// A table view that turns the Delete key into the same `delete:` action as Edit > Delete.
final class WordListTableView: NSTableView {
    override func keyDown(with event: NSEvent) {
        if event.specialKey == .delete || event.specialKey == .deleteForward {
            NSApplication.shared.sendAction(#selector(NSText.delete(_:)), to: nil, from: self)
        } else {
            super.keyDown(with: event)
        }
    }
}
#endif
