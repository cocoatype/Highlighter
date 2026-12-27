//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

/// A window that keeps the sheet it's asked to show, rather than putting it on screen.
final class SpySheetWindow: NSWindow {
    private(set) var begunSheet: NSWindow?
    private var completionHandler: ((NSApplication.ModalResponse) -> Void)?

    override func beginSheet(_ sheetWindow: NSWindow, completionHandler handler: ((NSApplication.ModalResponse) -> Void)?) {
        begunSheet = sheetWindow
        completionHandler = handler
    }

    func respondToSheet(with response: NSApplication.ModalResponse) {
        completionHandler?(response)
    }
}
#endif
