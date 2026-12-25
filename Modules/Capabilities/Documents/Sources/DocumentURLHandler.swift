//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import Foundation

import FactoryKit

import MainMenu
import URLParsing

/// Handles URLs that the app is asked to open, like `DesktopSceneURLHandler` does in the Catalyst app.
///
/// Any app or web page can send these, so anything that isn't a file or a page of the Black Highlighter website is ignored.
@MainActor
public struct DocumentURLHandler {
    public init() {}

    public func handle(_ url: URL) {
        switch URLParser().parse(url) {
        case .image(let fileURL): documentOpener.openDocument(at: fileURL)
        case .website(let webURL): websiteOpener.open(webURL)
        case .callbackAction, .invalid: break
        }
    }

    // MARK: Boilerplate

    @Injected(\.documentOpener) private var documentOpener
    @Injected(\.websiteOpener) private var websiteOpener
}
#endif
