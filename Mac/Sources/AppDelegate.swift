//  Created by Geoff Pado on 11/26/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import AppKit

import Documents
import MainMenu

final class AppDelegate: NSObject, NSApplicationDelegate, ClipboardMenuActions, NSMenuItemValidation {
    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
        true
    }

    // An image document always has an image, so don't open an empty, untitled
    // one at launch.
    func applicationShouldOpenUntitledFile(_ sender: NSApplication) -> Bool {
        false
    }

    // MARK: Menu

    func newDocumentFromClipboard(_ sender: Any?) {
        ClipboardDocumentOpener().openDocument()
    }

    func validateMenuItem(_ menuItem: NSMenuItem) -> Bool {
        switch menuItem.action {
        case #selector(newDocumentFromClipboard(_:)): ClipboardDocumentOpener().canOpenDocument
        default: true
        }
    }
}
