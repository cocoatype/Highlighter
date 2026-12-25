//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

/// The actions of menu items that use the clipboard to make documents.
@MainActor
@objc public protocol ClipboardMenuActions {
    func newDocumentFromClipboard(_ sender: Any?)
}
#endif
