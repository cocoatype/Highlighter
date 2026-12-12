//  Created by Geoff Pado on 12/12/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

import FactoryKit

import ErrorHandling

/// A menu item that opens a page of the Black Highlighter website, like the
/// items in the Catalyst app's Help menu.
final class WebsiteMenuItem: NSMenuItem {
    let url: URL

    init(title: String, path: String) {
        url = Self.websiteBaseURL.appending(path: path)
        super.init(title: title, action: #selector(openPage(_:)), keyEquivalent: "")
        // The menu keeps the item alive, and `target` is weak, so the item
        // can be its own target.
        target = self
    }

    @objc func openPage(_ sender: Any?) {
        websiteOpener.open(url)
    }

    // MARK: Boilerplate

    @Injected(\.websiteOpener) private var websiteOpener

    private static let websiteBaseURL: URL = {
        guard let url = URL(string: "https://blackhighlighter.app/") else {
            Container.shared.errorHandler().crash("Error creating the website base URL")
        }
        return url
    }()

    @available(*, unavailable)
    required init(coder: NSCoder) {
        fatalError("\(String(describing: type(of: Self.self))) does not implement init(coder:)")
    }
}
#endif
