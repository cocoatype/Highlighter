//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

import Tools

/// Shows the current tool, with a menu to pick another one.
final class ToolPickerItem: NSMenuToolbarItem {
    static let identifier = NSToolbarItem.Identifier("ToolPickerItem.identifier")

    init(delegate: any ToolPickerItemDelegate) {
        self.delegate = delegate
        super.init(itemIdentifier: Self.identifier)
        label = Strings.ToolPickerItem.label

        // The item's original menu hides the first item that's added to it, because it's for a pull-down button.
        let menu = NSMenu(title: label)
        menu.items = HighlighterTool.allCases.map { tool in
            let item = NSMenuItem(title: Self.title(for: tool), action: #selector(selectTool(_:)), keyEquivalent: "")
            item.target = self
            item.image = tool.image
            item.representedObject = tool
            return item
        }
        self.menu = menu
        update()
    }

    override func validate() {
        super.validate()
        update()
    }

    @objc private func selectTool(_ sender: NSMenuItem) {
        guard let tool = sender.representedObject as? HighlighterTool else { return }
        delegate?.highlighterTool = tool
        update()
    }

    private func update() {
        // the toolbar validates its items after most events, so only change them when it's necessary
        guard let tool = delegate?.highlighterTool, tool != displayedTool else { return }
        displayedTool = tool

        image = tool.image.withSymbolConfiguration(NSImage.SymbolConfiguration(scale: .large))
        toolTip = Self.title(for: tool)

        for item in menu.items {
            item.state = item.representedObject as? HighlighterTool == tool ? .on : .off
        }
    }

    private static func title(for tool: HighlighterTool) -> String {
        switch tool {
        case .magic: Strings.ToolPickerItem.magicToolItem
        case .lasso: Strings.ToolPickerItem.lassoToolItem
        case .manual: Strings.ToolPickerItem.manualToolItem
        case .eraser: Strings.ToolPickerItem.eraserToolItem
        }
    }

    // MARK: Boilerplate

    private var displayedTool: HighlighterTool?
    private weak var delegate: (any ToolPickerItemDelegate)?
}
#endif
