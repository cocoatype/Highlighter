//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

import DesignSystem

// Every window shares the color panel, so only the main window is connected to it. This uses the panel's notification
// rather than `changeColor(_:)` because a text field with the keyboard focus would get that instead.
extension EditorWindowController: ColorPickerActions {
    func showColorPanel(_ sender: Any?) {
        // toolbar items can be clicked without making their window the main one
        window?.makeMain()

        let colorPanel = NSColorPanel.shared
        colorPanel.color = NSColor(color)
        // redactions are always opaque
        colorPanel.showsAlpha = false
        colorPanel.orderFront(sender)
    }

    public func windowDidBecomeMain(_ notification: Notification) {
        // don't make the panel until it's needed
        if NSColorPanel.sharedColorPanelExists {
            NSColorPanel.shared.color = NSColor(color)
        }

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(colorPanelColorDidChange(_:)),
            name: NSColorPanel.colorDidChangeNotification,
            object: nil
        )
    }

    public func windowDidResignMain(_ notification: Notification) {
        NotificationCenter.default.removeObserver(self, name: NSColorPanel.colorDidChangeNotification, object: nil)
    }

    @objc private func colorPanelColorDidChange(_ notification: Notification) {
        guard let colorPanel = notification.object as? NSColorPanel else { return }
        color = RGB(color: colorPanel.color)
    }
}
#endif
