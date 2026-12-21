//  Created by Geoff Pado on 12/12/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit
import Testing

import FactoryKit
import FactoryTesting

import MainMenuDoubles

@testable import MainMenu

@MainActor @Suite(.container)
struct HelpMenuTests {
    private let opener = SpyWebsiteOpener()

    init() {
        let opener = opener
        Container.shared.websiteOpener.register { opener }
    }

    @Test func listsTheWebsiteItemsInOrder() {
        let titles = helpMenu.items.map(\.title)

        #expect(titles == [
            "About Black Highlighter",
            "Privacy Policy",
            "Acknowledgements",
            "Contact the Developer",
            "",
            "Write a Review…",
        ])
    }

    @Test(arguments: [
        ("About Black Highlighter", "https://blackhighlighter.app/about"),
        ("Privacy Policy", "https://blackhighlighter.app/privacy"),
        ("Acknowledgements", "https://blackhighlighter.app/acknowledgements"),
        ("Contact the Developer", "https://blackhighlighter.app/contact"),
    ])
    func itemOpensItsWebsitePage(title: String, urlString: String) throws {
        let item = try #require(helpMenu.item(withTitle: title))
        let action = try #require(item.action)

        NSApplication.shared.sendAction(action, to: item.target, from: item)

        #expect(opener.openedURLs == [URL(string: urlString)])
    }

    private var helpMenu: NSMenu {
        MainMenuBuilder.build(appName: "Black Highlighter").help
    }
}
#endif
