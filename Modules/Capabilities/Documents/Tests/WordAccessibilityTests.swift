//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit
import Testing
import Vision

import DesignSystem
import EditingEngine
import Observations
import Redactions

@testable import Documents

/// The image has the words "one two three", from top to bottom.
@MainActor
struct WordAccessibilityTests {
    private let redactionList = RedactionList()
    private let canvas: EditorCanvasView
    private let window: NSWindow
    private var view: WordAccessibilityView { canvas.wordAccessibilityView }

    init() throws {
        let size = CGSize(width: 400, height: 400)
        canvas = EditorCanvasView(image: NSImage(size: size), pixelSize: size, redactionList: redactionList)
        window = NSWindow(
            contentRect: CGRect(x: 100, y: 200, width: 200, height: 200),
            styleMask: .borderless,
            backing: .buffered,
            defer: true
        )
        window.contentView = canvas
        canvas.layoutSubtreeIfNeeded()

        let words = ["one", "two", "three"].enumerated().compactMap { index, word in
            RecognizedTextObservation(
                RecognizedText(
                    recognizedText: StubVisionText(
                        string: word,
                        boundingBox: CGRect(x: 0, y: 0.75 - 0.25 * CGFloat(index), width: 0.5, height: 0.25)
                    ),
                    uuid: UUID()
                ),
                imageSize: size
            )
        }
        canvas.recognizedTextObservations = words
        try #require(view.wordElements.count == 3)
    }

    // MARK: Words

    @Test func wordsAreButtonsInReadingOrder() {
        let children = view.accessibilityChildren() as? [WordAccessibilityElement]

        #expect(children?.map { $0.accessibilityLabel() } == ["one", "two", "three"])
        #expect(children?.allSatisfy { $0.accessibilityRole() == .button } == true)
        #expect(children?.allSatisfy { $0.isAccessibilityEnabled() } == true)
    }

    @Test func theWordsAreTheOnlyThingInTheCanvas() {
        let children = canvas.accessibilityChildren() as? [NSView]

        #expect(children == [view])
        #expect(view.accessibilityRole() == .group)
    }

    // the image is shown at half size, and screen coordinates have their origin at the bottom left
    @Test func wordFramesAreWhereTheWordsAreOnScreen() {
        #expect(view.wordElements[0].accessibilityFrame() == CGRect(x: 100, y: 350, width: 100, height: 50))
        #expect(view.wordElements[2].accessibilityFrame() == CGRect(x: 100, y: 250, width: 100, height: 50))
    }

    @Test func pressingAWordTogglesItsRedaction() {
        let element = view.wordElements[1]
        #expect(element.accessibilityValue() == nil)

        #expect(element.accessibilityPerformPress())
        #expect(redactionList.redactions == [Redaction(element.word.observation, rgb: RGB(hex: 0x000000))])
        #expect(element.accessibilityValue() as? String == "Redacted")

        #expect(element.accessibilityPerformPress())
        #expect(redactionList.redactions.isEmpty)
        #expect(element.accessibilityValue() == nil)
    }

    // this is how VoiceOver finds what's under the pointer
    @Test func wordsCanBeFoundByTheirPositionOnScreen() {
        for element in view.wordElements {
            let frame = element.accessibilityFrame()
            let foundElement = window.accessibilityHitTest(CGPoint(x: frame.midX, y: frame.midY))
            #expect(foundElement as? WordAccessibilityElement === element)
        }
    }

    @Test func clicksGoToTheStrokeView() {
        #expect(canvas.hitTest(CGPoint(x: 50, y: 175)) === canvas.strokeView)
    }

    @available(macOS 14, *)
    @Test func pressingASlantedWordTwiceRemovesItsRedaction() throws {
        let recognizedText = RecognizedText(recognizedText: SlantedVisionText(), uuid: UUID())
        canvas.recognizedTextObservations = [
            try #require(RecognizedTextObservation(recognizedText, imageSize: CGSize(width: 400, height: 400))),
        ]
        let element = try #require(view.wordElements.first)

        #expect(element.accessibilityPerformPress())
        #expect(element.accessibilityValue() as? String == "Redacted")

        #expect(element.accessibilityPerformPress())
        #expect(redactionList.redactions.isEmpty)
    }

    // MARK: Rotor

    @Test func theRotorMovesBetweenRedactedWords() throws {
        let elements = view.wordElements
        canvas.redact([elements[0].word.observation, elements[2].word.observation], joinSiblings: false)

        #expect(try search(.next, from: nil) === elements[0])
        #expect(try search(.next, from: elements[0]) === elements[2])
        #expect(try search(.next, from: elements[2]) == nil)
        #expect(try search(.previous, from: nil) === elements[2])
        #expect(try search(.previous, from: elements[2]) === elements[0])
        #expect(try search(.previous, from: elements[0]) == nil)
    }

    @Test func theRotorOnlyFindsWordsThatMatchTheFilter() throws {
        let elements = view.wordElements
        canvas.redact(elements.map(\.word.observation), joinSiblings: false)

        #expect(try search(.next, from: nil, filter: "T") === elements[1])
        #expect(try search(.next, from: elements[1], filter: "T") === elements[2])
        #expect(try search(.previous, from: elements[1], filter: "T") == nil)
    }

    private func search(
        _ direction: NSAccessibilityCustomRotor.SearchDirection,
        from element: WordAccessibilityElement?,
        filter: String = ""
    ) throws -> WordAccessibilityElement? {
        let rotor = try #require(view.accessibilityCustomRotors().first)
        #expect(rotor.label == "Redacted Words")

        let parameters = NSAccessibilityCustomRotor.SearchParameters()
        parameters.searchDirection = direction
        parameters.currentItem = element.map { NSAccessibilityCustomRotor.ItemResult(targetElement: $0) }
        parameters.filterString = filter
        return rotor.itemSearchDelegate?.rotor(rotor, resultFor: parameters)?.targetElement as? WordAccessibilityElement
    }

    // Vision can't make slanted rectangles from their corners before macOS 14
    @available(macOS 14, *)
    private struct SlantedVisionText: VisionText {
        let string = "slanted"

        func boundingBox(for range: Range<String.Index>) throws -> VNRectangleObservation? {
            VNRectangleObservation(
                requestRevision: VNDetectRectanglesRequestRevision1,
                topLeft: CGPoint(x: 0.1, y: 0.4),
                topRight: CGPoint(x: 0.5, y: 0.7),
                bottomRight: CGPoint(x: 0.56, y: 0.62),
                bottomLeft: CGPoint(x: 0.16, y: 0.32)
            )
        }
    }
}
#endif
