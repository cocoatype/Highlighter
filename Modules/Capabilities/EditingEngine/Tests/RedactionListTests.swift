//  Created by Geoff Pado on 12/20/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Foundation
import Testing

import DesignSystem
import Geometry
import Redactions

@testable import EditingEngine

@MainActor
struct RedactionListTests {
    private let list = RedactionList()
    private let first = Self.redaction(x: 0)
    private let second = Self.redaction(x: 50)

    // MARK: Adding and removing

    @Test func addingAppendsRedactions() {
        list.add(first)
        list.add([second])

        #expect(list.redactions == [first, second])
    }

    @Test func removingOnlyRemovesMatchingRedactions() {
        list.add([first, second])

        list.remove([first])

        #expect(list.redactions == [second])
    }

    @Test func removingWithPredicateOnlyRemovesMatchingRedactions() {
        list.add([first, second])

        list.removeRedactions { $0 == second }

        #expect(list.redactions == [first])
    }

    @Test func removingAllRedactionsEmptiesTheList() {
        list.add([first, second])

        list.removeAllRedactions()

        #expect(list.redactions.isEmpty)
    }

    // MARK: Undo

    @Test func addingCanBeUndoneAndRedone() {
        list.add(first)
        let undoManager = provideUndoManager()
        grouped(undoManager) { list.add(second) }

        undoManager.undo()
        #expect(list.redactions == [first])

        undoManager.redo()
        #expect(list.redactions == [first, second])
    }

    @Test func removingCanBeUndoneAndRedone() {
        list.add([first, second])
        let undoManager = provideUndoManager()
        grouped(undoManager) { list.remove([first]) }

        undoManager.undo()
        #expect(list.redactions == [first, second])

        undoManager.redo()
        #expect(list.redactions == [second])
    }

    @Test func changingNothingDoesNotRegisterUndo() {
        list.undoManagerProvider = {
            Issue.record("Tried to register an undo action")
            return nil
        }

        list.add([])
        list.remove([first])
        list.removeAllRedactions()
    }

    // MARK: Notifications

    @Test func everyChangePostsNotification() async {
        await confirmation(expectedCount: 4) { changed in
            let undoManager = provideUndoManager()
            let observer = observeChanges { changed() }
            defer { NotificationCenter.default.removeObserver(observer) }

            grouped(undoManager) { list.add(first) }
            undoManager.undo()
            undoManager.redo()
            grouped(undoManager) { list.removeAllRedactions() }
        }
    }

    @Test func changingNothingDoesNotPostNotification() async {
        await confirmation(expectedCount: 0) { changed in
            let observer = observeChanges { changed() }
            defer { NotificationCenter.default.removeObserver(observer) }

            list.add([])
            list.remove([first])
            list.removeAllRedactions()
        }
    }

    // MARK: Helpers

    private static func redaction(x: Double) -> Redaction {
        let shape = Shape(
            bottomLeft: CGPoint(x: x, y: 10),
            bottomRight: CGPoint(x: x + 10, y: 10),
            topLeft: CGPoint(x: x, y: 0),
            topRight: CGPoint(x: x + 10, y: 0)
        )
        return Redaction(rgb: RGB(hex: 0x000000), parts: [.shape(shape)])
    }

    /// Gives the list an undo manager whose groups are made with `grouped(_:_:)`, rather than by the run loop.
    private func provideUndoManager() -> UndoManager {
        let undoManager = UndoManager()
        undoManager.groupsByEvent = false
        list.undoManagerProvider = { undoManager }
        return undoManager
    }

    private func grouped(_ undoManager: UndoManager, _ change: () -> Void) {
        undoManager.beginUndoGrouping()
        change()
        undoManager.endUndoGrouping()
    }

    private func observeChanges(_ handler: @escaping @Sendable () -> Void) -> any NSObjectProtocol {
        NotificationCenter.default.addObserver(forName: RedactionList.redactionsDidChange, object: list, queue: nil) { _ in
            handler()
        }
    }
}
