//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

import MainMenu

/// Shows or hides the Find bar.
final class FindItem: NSToolbarItem {
    static let identifier = NSToolbarItem.Identifier("FindItem.identifier")

    init(target: any FindMenuActions) {
        super.init(itemIdentifier: Self.identifier)
        label = Strings.FindItem.label
        toolTip = label
        image = NSImage(systemSymbolName: "magnifyingglass", accessibilityDescription: label)
        isBordered = true

        self.target = target
        action = #selector((any FindMenuActions).toggleFind(_:))
    }
}
#endif
