//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import Foundation
import Testing

import FactoryKit
import FactoryTesting

import MainMenu
import MainMenuDoubles

@testable import Documents

@MainActor @Suite(.container)
struct DocumentURLHandlerTests {
    private let documentOpener = SpyDocumentOpener()
    private let websiteOpener = SpyWebsiteOpener()

    init() {
        Container.shared.documentOpener.register { @MainActor [documentOpener] in documentOpener }
        Container.shared.websiteOpener.register { [websiteOpener] in websiteOpener }
    }

    @Test func filesWithoutADocumentClassGoToTheDocumentOpener() {
        let url = URL(fileURLWithPath: "/Users/someone/Documents/notes.txt")

        DocumentURLHandler().handle(url)

        #expect(documentOpener.openedURLs == [url])
        #expect(websiteOpener.openedURLs.isEmpty)
    }

    @Test func websiteURLsOpenInTheBrowserSecurely() throws {
        let url = try #require(URL(string: "highlighter://blackhighlighter.app/releases"))

        DocumentURLHandler().handle(url)

        #expect(websiteOpener.openedURLs == [URL(string: "https://blackhighlighter.app/releases")])
        #expect(documentOpener.openedURLs.isEmpty)
    }

    @Test(arguments: [
        "highlighter://",
        "highlighter:///Users/someone/Pictures/image.png",
        "highlighter://open?url=file:///Users/someone/Pictures/image.png",
        "highlighter://example.com/",
        "highlighter://blackhighlighter.app.example.com/",
        "highlighter://blackhighlighter.app@example.com/",
        // a small PNG, which the iOS app opens but the Catalyst app doesn't
        "highlighter://x-callback-url/open?imageData=iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==",
    ])
    func otherURLsAreIgnored(urlString: String) throws {
        let url = try #require(URL(string: urlString))

        DocumentURLHandler().handle(url)

        #expect(documentOpener.openedURLs.isEmpty)
        #expect(websiteOpener.openedURLs.isEmpty)
    }
}
#endif
