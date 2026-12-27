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
import Detections
import Geometry
import Logging
import LoggingDoubles
import Redactions
import Tools

@testable import Documents

/// The image has one word in its bottom left quarter, from (0, 100) to (200, 200).
@MainActor @Suite(.container)
struct EditorCanvasViewTextStrokeTests {
    private static let wordBounds = CGRect(x: 0, y: 100, width: 200, height: 100)
    private let editor: TestEditor

    init() async throws {
        Container.shared.defaults.register { @MainActor in StubDefaultsProvider() }
        Container.shared.logger.register { StubLogger() }

        editor = TestEditor()
        try await Self.recognizeText(in: editor)
    }

    // MARK: Magic Highlighter

    @Test func theMagicHighlighterIsTheDefaultTool() {
        #expect(editor.canvas.highlighterTool == .magic)
        #expect(editor.canvas.strokeView.highlighterTool == .magic)
    }

    @Test func draggingOverTextRedactsIt() {
        editor.canvas.color = RGB(hex: 0x336699)

        editor.drag([CGPoint(x: 50, y: 150), CGPoint(x: 150, y: 150)])

        #expect(redactedAreas == [Self.wordBounds])
        #expect(editor.redactionList.redactions.first?.rgb == RGB(hex: 0x336699))
    }

    @Test func draggingAwayFromTextDoesNotRedactAnything() {
        editor.drag([CGPoint(x: 50, y: 50), CGPoint(x: 350, y: 50)])

        #expect(editor.redactionList.redactions.isEmpty)
    }

    // the second click moves slightly
    @Test(arguments: [
        [CGPoint(x: 20, y: 110)],
        [CGPoint(x: 20, y: 110), CGPoint(x: 21, y: 112)],
    ])
    func clickingAnywhereOnAWordRedactsIt(points: [CGPoint]) {
        editor.drag(points)

        #expect(redactedAreas == [Self.wordBounds])
    }

    @Test func doubleClickingAWordRedactsItOnce() {
        editor.drag([CGPoint(x: 20, y: 110)])
        editor.drag([CGPoint(x: 20, y: 110)])

        #expect(redactedAreas == [Self.wordBounds])
    }

    @Test func clickingAWordAgainInAnotherColorRedactsItInThatColor() {
        editor.drag([CGPoint(x: 20, y: 110)])
        editor.canvas.color = RGB(hex: 0x336699)
        editor.drag([CGPoint(x: 20, y: 110)])

        #expect(editor.redactionList.redactions.map(\.rgb) == [RGB(hex: 0x000000), RGB(hex: 0x336699)])
    }

    // moving 4 pixels in the image is a drag at full size, but only 2 points on screen at half size
    @Test func clicksCanMoveTheSameDistanceOnScreenAtAnyScale() async throws {
        let click = [CGPoint(x: 20, y: 110), CGPoint(x: 20, y: 114)]
        editor.drag(click)
        #expect(editor.redactionList.redactions.isEmpty)

        let smallEditor = TestEditor(canvasSize: CGSize(width: 200, height: 100))
        try await Self.recognizeText(in: smallEditor)
        smallEditor.drag(click)
        #expect(smallEditor.redactionList.redactions.count == 1)
    }

    @Test func clickingAwayFromTextDoesNotRedactAnything() {
        editor.drag([CGPoint(x: 220, y: 150)])

        #expect(editor.redactionList.redactions.isEmpty)
    }

    @Test func choosingTheMagicHighlighterShowsTheTextInTheCurrentColor() async {
        editor.canvas.highlighterTool = .manual
        editor.canvas.color = RGB(hex: 0x336699)

        editor.canvas.highlighterTool = .magic
        await editor.canvas.overlayTask?.value

        #expect(editor.canvas.textOverlayView.redactions.map(\.rgb) == [RGB(hex: 0x336699)])
    }

    // MARK: Lasso

    @Test func circlingTextWithTheLassoRedactsIt() {
        editor.canvas.highlighterTool = .lasso

        editor.drag([
            CGPoint(x: 80, y: 120),
            CGPoint(x: 160, y: 120),
            CGPoint(x: 160, y: 180),
            CGPoint(x: 40, y: 180),
            CGPoint(x: 40, y: 120),
        ])

        #expect(redactedAreas == [Self.wordBounds])
    }

    @Test func clickingWithTheLassoDoesNotRedactAnything() {
        editor.canvas.highlighterTool = .lasso

        editor.drag([CGPoint(x: 20, y: 110)])

        #expect(editor.redactionList.redactions.isEmpty)
    }

    // MARK: Helpers

    private static func recognizeText(in editor: TestEditor) async throws {
        let image = try DetectableImage.blank(width: 400, height: 200)
        editor.canvas.textObservations = []
        editor.canvas.recognizedTextObservations = try await StubTextDetector().recognizeText(in: image)
        await editor.canvas.redactableCharacterObservationsUpdated()
    }

    private var redactedAreas: [CGRect] {
        editor.redactionList.redactions.flatMap(\.parts).compactMap { part in
            guard case .shape(let shape) = part else { return nil }
            return shape.boundingBox
        }
    }
}
#endif
