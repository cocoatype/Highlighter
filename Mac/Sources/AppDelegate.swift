//  Created by Geoff Pado on 11/26/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import AppKit

import FactoryKit

import Defaults
import Documents
import MainMenu
import Purchasing
import SettingsWindow

final class AppDelegate: NSObject, NSApplicationDelegate, ClipboardMenuActions, NSMenuItemValidation,
    SettingsMenuActions {
    func applicationWillFinishLaunching(_ notification: Notification) {
        purchaseRepository.start()
        Defaults.performMigrations()
    }

    func applicationSupportsSecureRestorableState(_ app: NSApplication) -> Bool {
        true
    }

    // An image document always has an image, so don't open an empty, untitled
    // one at launch.
    func applicationShouldOpenUntitledFile(_ sender: NSApplication) -> Bool {
        false
    }

    // Only gets URLs that AppKit doesn't have a document class for. It opens image files itself.
    func application(_ application: NSApplication, open urls: [URL]) {
        urls.forEach(DocumentURLHandler().handle(_:))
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

    // MARK: Settings

    private lazy var settingsWindowController = SettingsWindowController()

    func showSettings(_ sender: Any?) {
        settingsWindowController.showWindow(sender)
    }

    // MARK: Boilerplate

    @Injected(\.purchaseRepository) private var purchaseRepository
}
