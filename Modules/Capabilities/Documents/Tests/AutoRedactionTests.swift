//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit
import Testing
import UniformTypeIdentifiers

import FactoryKit
import FactoryTesting

import DefaultsDoubles
import DesignSystem
import Detections
import EditingEngine
import Geometry
import Redactions

@testable import Defaults
@testable import Documents

/// The only text in any image is the word "text", in the bottom left quarter.
///
/// These run one at a time, because every auto-redactor responds to the settings notifications that they post.
@MainActor @Suite(.container, .serialized)
struct AutoRedactionTests {
    @Test(.timeLimit(.minutes(1)))
    func openingADocumentRedactsTheWordsInTheList() async throws {
        Container.shared.defaults.register { @MainActor in StubDefaultsProvider(autoRedactions: ["text": true]) }
        Container.shared.textDetector.register { StubTextDetector() }
        let document = ImageDocument()
        try document.read(from: ImageDocumentTests.pngData(width: 8, height: 8), ofType: UTType.png.identifier)

        document.makeWindowControllers()

        // text detection starts on its own, and finishes later. The time limit fails the test if the document is never
        // redacted, or is never marked as edited.
        while document.redactions.isEmpty || document.isDocumentEdited == false {
            try await Task.sleep(for: .milliseconds(10))
        }
        #expect(document.redactions.map(\.parts) == [[.shape(Self.rectangle(CGRect(x: 0, y: 4, width: 4, height: 4)))]])

        document.close()
    }

    @Test func changingTheListUpdatesTheRedactions() async throws {
        let defaults = StubDefaultsProvider(autoRedactions: ["text": false])
        Container.shared.defaults.register { defaults }
        let redactionList = RedactionList()
        let canvas = try await Self.canvas(redactionList: redactionList)
        let autoRedactor = AutoRedactor(canvas: canvas)
        let otherRedaction = Redaction(rgb: RGB(hex: 0x336699), parts: [
            .shape(Self.rectangle(CGRect(x: 300, y: 0, width: 50, height: 20))),
        ])
        redactionList.add(otherRedaction)

        autoRedactor.autoRedact()
        #expect(redactionList.redactions == [otherRedaction])

        Self.setAutoRedactions(["text": true], in: defaults)
        #expect(redactionList.redactions.count == 2)

        // the word stays redacted, without being redacted again
        Self.setAutoRedactions(["text": true, "other": true], in: defaults)
        #expect(redactionList.redactions.count == 2)

        Self.setAutoRedactions(["text": false, "other": true], in: defaults)
        #expect(redactionList.redactions == [otherRedaction])
    }

    // MARK: Helpers

    private static func canvas(redactionList: RedactionList) async throws -> EditorCanvasView {
        let size = CGSize(width: 400, height: 200)
        let image = try DetectableImage.blank(width: 400, height: 200)
        let canvas = EditorCanvasView(image: nil, pixelSize: size, redactionList: redactionList)
        canvas.textObservations = []
        canvas.recognizedTextObservations = try await StubTextDetector().recognizeText(in: image)
        await canvas.redactableCharacterObservationsUpdated()
        return canvas
    }

    private static func setAutoRedactions(_ autoRedactions: [String: Bool], in defaults: StubDefaultsProvider) {
        defaults.set(autoRedactions, for: Keys.autoRedactionsSet)
        // the stub doesn't announce changes like the real defaults do
        NotificationCenter.default.post(name: Keys.autoRedactionsSet.valueDidChange, object: nil)
    }

    private static func rectangle(_ rect: CGRect) -> Shape {
        Shape(
            bottomLeft: CGPoint(x: rect.minX, y: rect.maxY),
            bottomRight: CGPoint(x: rect.maxX, y: rect.maxY),
            topLeft: CGPoint(x: rect.minX, y: rect.minY),
            topRight: CGPoint(x: rect.maxX, y: rect.minY)
        )
    }
}
#endif
