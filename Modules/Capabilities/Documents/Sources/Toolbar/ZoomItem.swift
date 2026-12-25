//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

import MainMenu

/// One of the buttons in a `ZoomItemGroup`.
final class ZoomItem: NSToolbarItem {
    init(identifier: String, label: String, symbolName: String, target: any ZoomMenuActions, action: Selector) {
        super.init(itemIdentifier: NSToolbarItem.Identifier(identifier))
        self.label = label
        toolTip = label
        image = NSImage(systemSymbolName: symbolName, accessibilityDescription: label)
        isBordered = true

        self.target = target
        self.action = action
    }
}
#endif
