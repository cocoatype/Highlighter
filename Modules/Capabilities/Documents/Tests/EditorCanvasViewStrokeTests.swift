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
import EditingEngine
import Logging
import LoggingDoubles
import Redactions
import Tools

@testable import Documents

@MainActor @Suite(.container)
struct EditorCanvasViewStrokeTests {
    init() {
        Container.shared.defaults.register { @MainActor in StubDefaultsProvider() }
        Container.shared.logger.register { StubLogger() }
    }

    @Test func draggingWithTheManualToolAddsARedactionAlongTheDrag() throws {
        let editor = TestEditor()
        editor.canvas.highlighterTool = .manual
        editor.canvas.color = RGB(hex: 0x336699)

        editor.drag([CGPoint(x: 100, y: 50), CGPoint(x: 200, y: 50), CGPoint(x: 300, y: 50)])

        let redaction = try #require(editor.redactionList.redactions.first)
        #expect(editor.redactionList.redactions.count == 1)
        #expect(redaction.rgb == RGB(hex: 0x336699))
        #expect(redaction.strokePath?.cgPath.boundingBoxOfPath == CGRect(x: 100, y: 50, width: 200, height: 0))
    }

    // the window shows the 400 by 200 image at half size, double size, and with space around it
    @Test(arguments: [
        (CGSize(width: 200, height: 100), 20),
        (CGSize(width: 800, height: 400), 5),
        (CGSize(width: 800, height: 1000), 5),
    ])
    func strokesFollowTheMouseAtAnyScale(canvasSize: CGSize, expectedLineWidth: CGFloat) throws {
        let editor = TestEditor(canvasSize: canvasSize)
        editor.canvas.highlighterTool = .manual

        editor.drag([CGPoint(x: 100, y: 50), CGPoint(x: 200, y: 50), CGPoint(x: 200, y: 150)])

        let path = try #require(editor.redactionList.redactions.first?.strokePath)
        #expect(path.lineWidth == expectedLineWidth)
        #expect(path.elements.first == .move(to: CGPoint(x: 100, y: 50)))
        #expect(path.elements.last == .line(to: CGPoint(x: 200, y: 150)))
    }

    @Test func clickingWithTheManualToolDoesNotAddAnInvisibleRedaction() {
        let editor = TestEditor()
        editor.canvas.highlighterTool = .manual

        editor.drag([CGPoint(x: 100, y: 50)])

        #expect(editor.redactionList.redactions.isEmpty)
    }

    @Test func mouseDownsOutsideOfTheImageAreIgnored() {
        let editor = TestEditor(canvasSize: CGSize(width: 400, height: 400))

        #expect(editor.canvas.hitTest(CGPoint(x: 200, y: 20)) is StrokeView == false)
        #expect(editor.canvas.hitTest(CGPoint(x: 200, y: 200)) is StrokeView)
    }

    @Test func theStrokeIsOnlyShownWhileDrawing() {
        let editor = TestEditor()
        let strokeLayer = editor.canvas.strokeView.strokeLayer
        editor.canvas.highlighterTool = .manual
        editor.canvas.color = RGB(hex: 0x336699)

        editor.mouseDown(at: CGPoint(x: 100, y: 50))
        editor.mouseDragged(to: CGPoint(x: 200, y: 50))
        #expect(strokeLayer.path?.boundingBoxOfPath == CGRect(x: 100, y: 50, width: 50, height: 0))
        #expect(strokeLayer.strokeColor == RGB(hex: 0x336699).cgColor)

        editor.mouseUp(at: CGPoint(x: 200, y: 50))
        #expect(strokeLayer.path == nil)
    }

    @Test func theStrokeIsNotAnimated() {
        let editor = TestEditor(canvasSize: CGSize(width: 200, height: 100))

        editor.mouseDown(at: CGPoint(x: 100, y: 50))
        editor.mouseDragged(to: CGPoint(x: 200, y: 50))

        #expect(editor.canvas.strokeView.strokeLayer.animationKeys()?.isEmpty != false)
    }

    @available(macOS 15.0, *)
    @Test func strokesAreLogged() {
        let logger = SpyLogger()
        Container.shared.logger.register { logger }
        let editor = TestEditor()
        editor.canvas.highlighterTool = .manual

        editor.drag([CGPoint(x: 100, y: 50), CGPoint(x: 200, y: 50)])

        let strokeEvent = StrokeTelemetryEventFactory().event(tool: .manual, rgb: RGB(hex: 0x000000))
        // the first stroke is also logged as a milestone
        #expect(logger.loggedEvents.map(\.name).contains(strokeEvent.name))
        #expect(logger.loggedEvents.count == 2)
    }
}
#endif
