//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import Foundation

import FactoryKit

import MainMenu
import URLParsing

/// Handles URLs that the app is asked to open, like `DesktopSceneURLHandler` does in the Catalyst app.
///
/// Any app or web page can send a `highlighter://` URL. `URLParser` never turns one into a file, and only accepts pages of
/// the Black Highlighter website, so the rest are ignored.
@MainActor
public struct DocumentURLHandler {
    public init() {}

    public func handle(_ url: URL) {
        switch URLParser().parse(url) {
        case .image(let fileURL):
            // AppKit opens images itself, so this is a file it has no document class for. Opening it shows the error.
            documentOpener.openDocument(at: fileURL)
        case .website(let webURL): websiteOpener.open(webURL)
        case .callbackAction, .invalid: break
        }
    }

    // MARK: Boilerplate

    @Injected(\.documentOpener) private var documentOpener
    @Injected(\.websiteOpener) private var websiteOpener
}
#endif
