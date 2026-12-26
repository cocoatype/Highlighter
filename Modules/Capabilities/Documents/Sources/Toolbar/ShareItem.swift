//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

/// Shows the services that can share the redacted image.
final class ShareItem: NSSharingServicePickerToolbarItem {
    static let identifier = NSToolbarItem.Identifier("ShareItem.identifier")

    init(delegate: any ShareItemDelegate) {
        sharer = ShareItemSharer(delegate: delegate)
        super.init(itemIdentifier: Self.identifier)
        label = Strings.ShareItem.label
        toolTip = label
        self.delegate = sharer
    }

    // MARK: Boilerplate

    // the item's own reference to its delegate is weak
    private let sharer: ShareItemSharer
}
#endif
