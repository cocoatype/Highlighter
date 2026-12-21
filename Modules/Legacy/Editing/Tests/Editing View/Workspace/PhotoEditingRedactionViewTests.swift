//  Created by Geoff Pado on 12/20/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Testing
import UIKit

import EditingEngine
import Geometry
import Redactions

@testable import Editing

@MainActor
struct PhotoEditingRedactionViewTests {
    private let redaction = Redaction(
        color: .black,
        parts: [
            .shape(Shape(
                bottomLeft: CGPoint(x: 0, y: 10),
                bottomRight: CGPoint(x: 10, y: 10),
                topLeft: CGPoint(x: 0, y: 0),
                topRight: CGPoint(x: 10, y: 0)
            )),
        ]
    )

    @Test func displaysRedactionsInList() {
        let list = RedactionList()
        let view = PhotoEditingRedactionView(redactionList: list)

        list.add(redaction)
        #expect(view.layer.sublayers?.count == 1)

        list.removeAllRedactions()
        #expect(view.layer.sublayers?.isEmpty ?? true)
    }

    @Test func ignoresChangesToOtherLists() {
        let view = PhotoEditingRedactionView(redactionList: RedactionList())

        RedactionList().add(redaction)

        #expect(view.layer.sublayers?.isEmpty ?? true)
    }

    @Test func workspaceChangesAreUndoneWithTheResponderChainUndoManager() {
        let container = UndoManagingView()
        let workspaceView = PhotoEditingWorkspaceView()
        container.addSubview(workspaceView)

        workspaceView.add([redaction])
        #expect(container.localUndoManager.canUndo)

        container.localUndoManager.undo()
        #expect(workspaceView.redactions.isEmpty)

        container.localUndoManager.redo()
        #expect(workspaceView.redactions == [redaction])
    }
}

private class UndoManagingView: UIView {
    let localUndoManager = UndoManager()
    override var undoManager: UndoManager? { localUndoManager }
}
