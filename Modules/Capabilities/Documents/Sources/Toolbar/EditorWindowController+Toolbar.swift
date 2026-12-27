//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

extension EditorWindowController: NSToolbarDelegate {
    func makeToolbar() -> NSToolbar {
        let toolbar = NSToolbar(identifier: "EditorWindowController.toolbar")
        toolbar.delegate = self
        toolbar.displayMode = .iconOnly
        return toolbar
    }

    public func toolbarDefaultItemIdentifiers(_ toolbar: NSToolbar) -> [NSToolbarItem.Identifier] {
        [
            ZoomItemGroup.identifier,
            FindItem.identifier,
            ColorPickerItem.identifier,
            ToolPickerItem.identifier,
            ShareItem.identifier,
        ]
    }

    public func toolbarAllowedItemIdentifiers(_ toolbar: NSToolbar) -> [NSToolbarItem.Identifier] {
        toolbarDefaultItemIdentifiers(toolbar)
    }

    public func toolbar(
        _ toolbar: NSToolbar,
        itemForItemIdentifier itemIdentifier: NSToolbarItem.Identifier,
        willBeInsertedIntoToolbar flag: Bool
    ) -> NSToolbarItem? {
        switch itemIdentifier {
        case ColorPickerItem.identifier: ColorPickerItem(target: self)
        case FindItem.identifier: FindItem(target: self)
        case ToolPickerItem.identifier: ToolPickerItem(delegate: self)
        case ZoomItemGroup.identifier: ZoomItemGroup(target: self)
        case ShareItem.identifier: ShareItem(delegate: self)
        default: nil
        }
    }
}
#endif
