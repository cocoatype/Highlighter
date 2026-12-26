//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

/// The search field in the Find bar.
final class MacSeekSearchField: NSSearchField {
    /// Gives the text its own undo history. It would otherwise use the window's, which is the document's, so typing
    /// would mark the document as edited.
    @objc(undoManagerForTextView:)
    func undoManager(for textView: NSTextView) -> UndoManager? { textUndoManager }

    private let textUndoManager = UndoManager()
}
#endif
