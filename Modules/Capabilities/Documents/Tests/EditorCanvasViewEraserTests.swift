//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit
import Testing

import FactoryKit
import FactoryTesting

import Defaults
import DefaultsDoubles
import DesignSystem
import Geometry
import Logging
import LoggingDoubles
import Redactions
import Tools

@testable import Documents

@MainActor @Suite(.container)
struct EditorCanvasViewEraserTests {
    private let editor = TestEditor()

    init() {
        Container.shared.defaults.register { @MainActor in StubDefaultsProvider() }
        Container.shared.logger.register { StubLogger() }
    }

    @Test func draggingAcrossRedactionsOnlyRemovesThoseRedactions() {
        // a stroke across the top of the image, with a shape on the left and another on the right below it
        editor.canvas.highlighterTool = .manual
        editor.drag([CGPoint(x: 50, y: 30), CGPoint(x: 350, y: 30)])
        editor.redactionList.add([Self.leftShape, Self.rightShape])
        editor.canvas.highlighterTool = .eraser

        editor.drag([CGPoint(x: 100, y: 10), CGPoint(x: 100, y: 150)])

        #expect(editor.redactionList.redactions == [Self.rightShape])
    }

    @Test func draggingBetweenRedactionsDoesNotRemoveThem() {
        editor.redactionList.add([Self.leftShape, Self.rightShape])
        editor.canvas.highlighterTool = .eraser

        editor.drag([CGPoint(x: 200, y: 10), CGPoint(x: 200, y: 190)])

        #expect(editor.redactionList.redactions == [Self.leftShape, Self.rightShape])
    }

    @Test func theEraserStrokeDoesNotUseTheRedactionColor() {
        editor.canvas.color = RGB(hex: 0x336699)
        editor.canvas.highlighterTool = .eraser

        editor.mouseDown(at: CGPoint(x: 100, y: 10))

        let expectedColor = NSColor.primaryExtraLight.withAlphaComponent(0.6).cgColor
        #expect(editor.canvas.strokeView.strokeLayer.strokeColor == expectedColor)
    }

    // MARK: Helpers

    private static let leftShape = redaction(x: 60)
    private static let rightShape = redaction(x: 260)

    /// A redaction that's 80 wide and 40 high.
    private static func redaction(x: CGFloat) -> Redaction {
        Redaction(rgb: RGB(hex: 0x000000), parts: [
            .shape(Shape(
                bottomLeft: CGPoint(x: x, y: 140),
                bottomRight: CGPoint(x: x + 80, y: 140),
                topLeft: CGPoint(x: x, y: 100),
                topRight: CGPoint(x: x + 80, y: 100)
            )),
        ])
    }
}
#endif
