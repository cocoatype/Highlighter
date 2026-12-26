//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

import MainMenu

/// The buttons to zoom out and in.
final class ZoomItemGroup: NSToolbarItemGroup {
    static let identifier = NSToolbarItem.Identifier("ZoomItemGroup.identifier")

    init(target: any ZoomMenuActions) {
        super.init(itemIdentifier: Self.identifier)
        label = Strings.ZoomItemGroup.label
        subitems = [
            ZoomItem(
                identifier: "ZoomOutItem.identifier",
                label: Strings.ZoomOutItem.label,
                symbolName: "minus.magnifyingglass",
                target: target,
                action: #selector((any ZoomMenuActions).zoomOut(_:))
            ),
            ZoomItem(
                identifier: "ZoomInItem.identifier",
                label: Strings.ZoomInItem.label,
                symbolName: "plus.magnifyingglass",
                target: target,
                action: #selector((any ZoomMenuActions).zoomIn(_:))
            ),
        ]
    }
}
#endif
