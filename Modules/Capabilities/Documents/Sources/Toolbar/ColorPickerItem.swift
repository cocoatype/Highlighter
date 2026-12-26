//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

/// Shows the color panel, to pick the color of new redactions.
final class ColorPickerItem: NSToolbarItem {
    static let identifier = NSToolbarItem.Identifier("ColorPickerItem.identifier")

    init(target: any ColorPickerActions) {
        super.init(itemIdentifier: Self.identifier)
        label = Strings.ColorPickerItem.label
        toolTip = label
        image = NSImage(systemSymbolName: "paintpalette", accessibilityDescription: label)
        isBordered = true

        self.target = target
        action = #selector((any ColorPickerActions).showColorPanel(_:))
    }
}
#endif
