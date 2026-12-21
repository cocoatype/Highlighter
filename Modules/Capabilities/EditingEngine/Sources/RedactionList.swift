//  Created by Geoff Pado on 12/20/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Foundation

import Redactions

/// The redactions applied to an image. Changes can be undone, and are announced with `redactionsDidChange`.
///
/// The list doesn't know what owns it, so it can belong to a view or to a document. The owner decides where undo
/// actions go by setting `undoManagerProvider`.
@MainActor
public final class RedactionList {
    /// Posted on the main actor after the redactions change. The object is the `RedactionList`.
    public nonisolated static let redactionsDidChange = Notification.Name("RedactionList.redactionsDidChange")

    /// Returns the undo manager to register changes with. It's called for every change, because a view's undo manager
    /// depends on where it is in the responder chain. Without one, changes can't be undone.
    public var undoManagerProvider: (() -> UndoManager?)?

    public private(set) var redactions = [Redaction]() {
        didSet(existingRedactions) {
            // redactions are only ever added or removed, so the count always changes when the contents do
            guard existingRedactions.count != redactions.count else { return }

            registerUndo(with: existingRedactions)
            NotificationCenter.default.post(name: Self.redactionsDidChange, object: self)
        }
    }

    public init() {}

    public func add(_ redaction: Redaction) {
        redactions.append(redaction)
    }

    public func add(_ newRedactions: [Redaction]) {
        redactions.append(contentsOf: newRedactions)
    }

    public func remove(_ removedRedactions: [Redaction]) {
        removeRedactions(where: { removedRedactions.contains($0) })
    }

    public func removeRedactions(where predicate: (Redaction) -> Bool) {
        redactions.removeAll(where: predicate)
    }

    public func removeAllRedactions() {
        redactions = []
    }

    // undoing sets the redactions again, which registers the matching redo
    private func registerUndo(with existingRedactions: [Redaction]) {
        undoManagerProvider?()?.registerUndo(withTarget: self) { redactionList in
            redactionList.redactions = existingRedactions
        }
    }
}
