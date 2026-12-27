//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

/// The AppKit app's Settings window. The app keeps one and shows it again each time.
public final class SettingsWindowController: NSWindowController, NSWindowDelegate {
    public init() {
        let window = NSWindow(contentViewController: SettingsViewController())
        window.title = Strings.SettingsWindowController.windowTitle
        window.styleMask = [.titled, .closable, .miniaturizable, .resizable]
        window.contentMinSize = NSSize(width: 640, height: 320)
        window.contentMaxSize = NSSize(width: 640, height: CGFloat.greatestFiniteMagnitude)
        window.setContentSize(NSSize(width: 640, height: 640))
        window.isReleasedWhenClosed = false
        // The app doesn't restore this window, so don't let AppKit try.
        window.isRestorable = false
        window.center()

        super.init(window: window)
        window.delegate = self
    }

    // Someone may have purchased from another window since this one was last used.
    public func windowDidBecomeKey(_ notification: Notification) {
        (contentViewController as? SettingsViewController)?.refreshPurchaseState()
    }

    // MARK: Boilerplate

    @available(*, unavailable)
    required init(coder: NSCoder) {
        let typeName = NSStringFromClass(type(of: self))
        fatalError("\(typeName) does not implement init(coder:)")
    }
}
#endif
