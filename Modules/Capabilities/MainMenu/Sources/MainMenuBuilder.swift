//  Created by Geoff Pado on 11/27/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

/// Builds the AppKit app's main menu: the application, File, Edit, View,
/// Window and Help menus with their standard items, and the Help menu's
/// links to the website. Feature commands are added with their features.
@MainActor
public enum MainMenuBuilder {
    /// Builds the main menu and installs it in `application`, including the
    /// Services, Window and Help menus that AppKit manages.
    public static func install(in application: NSApplication) {
        let menus = build(appName: appName(in: .main))
        application.mainMenu = menus.main
        application.servicesMenu = menus.services
        application.windowsMenu = menus.window
        application.helpMenu = menus.help
    }

    struct Menus {
        let main: NSMenu
        let services: NSMenu
        let window: NSMenu
        let help: NSMenu
    }

    static func build(appName: String) -> Menus {
        let services = NSMenu(title: Strings.MainMenuBuilder.servicesMenuTitle)
        let window = windowMenu()
        let help = helpMenu(appName: appName)

        let main = NSMenu()
        for submenu in [
            applicationMenu(appName: appName, services: services),
            fileMenu(),
            editMenu(),
            viewMenu(),
            window,
            help,
        ] {
            let item = NSMenuItem(title: submenu.title, action: nil, keyEquivalent: "")
            item.submenu = submenu
            main.addItem(item)
        }

        return Menus(main: main, services: services, window: window, help: help)
    }

    static func appName(in bundle: Bundle) -> String {
        let name = bundle.object(forInfoDictionaryKey: "CFBundleDisplayName")
            ?? bundle.object(forInfoDictionaryKey: "CFBundleName")
        return name as? String ?? ProcessInfo.processInfo.processName
    }

    // MARK: Menus

    private static func applicationMenu(appName: String, services: NSMenu) -> NSMenu {
        let servicesItem = NSMenuItem(title: services.title, action: nil, keyEquivalent: "")
        servicesItem.submenu = services

        let hideOthersItem = item(
            Strings.MainMenuBuilder.hideOthersItemTitle,
            #selector(NSApplication.hideOtherApplications(_:)),
            "h",
            [.command, .option]
        )

        // The application menu's title is replaced by the app name in the menu bar.
        return menu(appName, items: [
            item(
                Strings.MainMenuBuilder.aboutItemTitleFormat(appName),
                #selector(NSApplication.orderFrontStandardAboutPanel(_:))
            ),
            .separator(),
            item(Strings.MainMenuBuilder.settingsItemTitle, #selector((any SettingsMenuActions).showSettings(_:)), ","),
            .separator(),
            servicesItem,
            .separator(),
            item(Strings.MainMenuBuilder.hideItemTitleFormat(appName), #selector(NSApplication.hide(_:)), "h"),
            hideOthersItem,
            item(Strings.MainMenuBuilder.showAllItemTitle, #selector(NSApplication.unhideAllApplications(_:))),
            .separator(),
            item(Strings.MainMenuBuilder.quitItemTitleFormat(appName), #selector(NSApplication.terminate(_:)), "q"),
        ])
    }

    /// AppKit adds the Open Recent menu after the item that sends
    /// `openDocument(_:)`, because the app's `Info.plist` declares a document
    /// type. Don't add one here, or there will be two.
    private static func fileMenu() -> NSMenu {
        menu(Strings.MainMenuBuilder.fileMenuTitle, items: [
            item(
                Strings.MainMenuBuilder.newFromClipboardItemTitle,
                #selector((any ClipboardMenuActions).newDocumentFromClipboard(_:)),
                "n",
                [.command, .option]
            ),
            item(Strings.MainMenuBuilder.openItemTitle, #selector(NSDocumentController.openDocument(_:)), "o"),
            .separator(),
            item(Strings.MainMenuBuilder.closeItemTitle, #selector(NSWindow.performClose(_:)), "w"),
            item(Strings.MainMenuBuilder.saveItemTitle, #selector(NSDocument.save(_:)), "s"),
            item(Strings.MainMenuBuilder.saveAsItemTitle, #selector(NSDocument.saveAs(_:)), "s", [.command, .shift]),
        ])
    }

    private static func editMenu() -> NSMenu {
        menu(Strings.MainMenuBuilder.editMenuTitle, items: [
            item(Strings.MainMenuBuilder.undoItemTitle, Selector(("undo:")), "z"),
            item(Strings.MainMenuBuilder.redoItemTitle, Selector(("redo:")), "z", [.command, .shift]),
            .separator(),
            item(Strings.MainMenuBuilder.cutItemTitle, #selector(NSText.cut(_:)), "x"),
            item(Strings.MainMenuBuilder.copyItemTitle, #selector(NSText.copy(_:)), "c"),
            item(Strings.MainMenuBuilder.pasteItemTitle, #selector(NSText.paste(_:)), "v"),
            item(Strings.MainMenuBuilder.deleteItemTitle, #selector(NSText.delete(_:))),
            item(Strings.MainMenuBuilder.selectAllItemTitle, #selector(NSText.selectAll(_:)), "a"),
            .separator(),
            item(Strings.MainMenuBuilder.findItemTitle, #selector((any FindMenuActions).toggleFind(_:)), "f"),
        ])
    }

    private static func viewMenu() -> NSMenu {
        // Command-+ needs the Shift key on many keyboards, so make Command-= do the same thing.
        let zoomInWithoutShiftItem = item(
            Strings.MainMenuBuilder.zoomInItemTitle,
            #selector((any ZoomMenuActions).zoomIn(_:)),
            "="
        )
        zoomInWithoutShiftItem.isHidden = true
        zoomInWithoutShiftItem.allowsKeyEquivalentWhenHidden = true

        return menu(Strings.MainMenuBuilder.viewMenuTitle, items: [
            item(
                Strings.MainMenuBuilder.showToolbarItemTitle,
                #selector(NSWindow.toggleToolbarShown(_:)),
                "t",
                [.command, .option]
            ),
            item(
                Strings.MainMenuBuilder.customizeToolbarItemTitle,
                #selector(NSWindow.runToolbarCustomizationPalette(_:))
            ),
            .separator(),
            item(Strings.MainMenuBuilder.zoomInItemTitle, #selector((any ZoomMenuActions).zoomIn(_:)), "+"),
            zoomInWithoutShiftItem,
            item(Strings.MainMenuBuilder.zoomOutItemTitle, #selector((any ZoomMenuActions).zoomOut(_:)), "-"),
            item(Strings.MainMenuBuilder.zoomToFitItemTitle, #selector((any ZoomMenuActions).zoomToFit(_:)), "9"),
            .separator(),
            item(
                Strings.MainMenuBuilder.enterFullScreenItemTitle,
                #selector(NSWindow.toggleFullScreen(_:)),
                "f",
                [.command, .control]
            ),
        ])
    }

    private static func windowMenu() -> NSMenu {
        menu(Strings.MainMenuBuilder.windowMenuTitle, items: [
            item(Strings.MainMenuBuilder.minimizeItemTitle, #selector(NSWindow.performMiniaturize(_:)), "m"),
            item(Strings.MainMenuBuilder.zoomItemTitle, #selector(NSWindow.performZoom(_:))),
            .separator(),
            item(
                Strings.MainMenuBuilder.bringAllToFrontItemTitle,
                #selector(NSApplication.arrangeInFront(_:))
            ),
        ])
    }

    private static func helpMenu(appName: String) -> NSMenu {
        menu(Strings.MainMenuBuilder.helpMenuTitle, items: [
            WebsiteMenuItem(title: Strings.MainMenuBuilder.websiteAboutItemTitleFormat(appName), path: "about"),
            WebsiteMenuItem(title: Strings.MainMenuBuilder.privacyItemTitle, path: "privacy"),
            WebsiteMenuItem(title: Strings.MainMenuBuilder.acknowledgementsItemTitle, path: "acknowledgements"),
            WebsiteMenuItem(title: Strings.MainMenuBuilder.contactItemTitle, path: "contact"),
            .separator(),
            WebsiteMenuItem(title: Strings.MainMenuBuilder.reviewItemTitle, path: "appstore-review"),
        ])
    }

    // MARK: Helpers

    private static func menu(_ title: String, items: [NSMenuItem]) -> NSMenu {
        let menu = NSMenu(title: title)
        menu.items = items
        return menu
    }

    private static func item(
        _ title: String,
        _ action: Selector,
        _ keyEquivalent: String = "",
        _ modifiers: NSEvent.ModifierFlags = .command
    ) -> NSMenuItem {
        let item = NSMenuItem(title: title, action: action, keyEquivalent: keyEquivalent)
        item.keyEquivalentModifierMask = modifiers
        return item
    }
}
#endif
