//  Created by Geoff Pado on 9/2/25.
//  Copyright © 2025 Cocoatype, LLC. All rights reserved.

#if targetEnvironment(macCatalyst)
import Foundation

class ZoomItemGroup: NSToolbarItemGroup {
    static let identifier = NSToolbarItem.Identifier("ZoomItemGroup.identifier")

    init(delegate: any ZoomItemDelegate) {
        super.init(itemIdentifier: Self.identifier)
        label = Strings.ZoomItemGroup.label
        subitems = [ZoomOutItem(delegate: delegate), ZoomInItem(delegate: delegate)]
    }
}
#endif
