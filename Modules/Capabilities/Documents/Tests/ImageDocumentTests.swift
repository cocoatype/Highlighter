//  Created by Geoff Pado on 11/26/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit
import Testing
import UniformTypeIdentifiers

import FactoryKit
import FactoryTesting

import DesignSystem
import Detections
import EditingEngine
import Geometry
import Redactions

@testable import Documents

@MainActor @Suite(.container)
struct ImageDocumentTests {
    @Test func readingAnImageLoadsIt() throws {
        let document = ImageDocument()

        try document.read(from: Self.pngData(width: 40, height: 20), ofType: UTType.png.identifier)

        let image = try #require(document.image)
        #expect(image.size == NSSize(width: 40, height: 20))
        #expect(document.redactions.isEmpty)
        #expect(document.isDocumentEdited == false)
    }

    @Test func readingNonImageDataThrows() {
        let document = ImageDocument()

        #expect(throws: CocoaError.self) {
            try document.read(from: Data("not an image".utf8), ofType: UTType.png.identifier)
        }
    }

    @Test func readingFromAFileLoadsTheImage() throws {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathExtension("png")
        try Self.pngData(width: 8, height: 8).write(to: url)
        defer { try? FileManager.default.removeItem(at: url) }

        let document = try ImageDocument(contentsOf: url, ofType: UTType.png.identifier)

        #expect(document.image != nil)
        #expect(document.fileURL == url)
        #expect(document.isDocumentEdited == false)
    }

    @Test func addingARedactionMarksTheDocumentEdited() throws {
        let document = ImageDocument()
        try document.read(from: Self.pngData(width: 8, height: 8), ofType: UTType.png.identifier)

        Self.asEvent { document.redactionList.add(Self.redaction) }

        #expect(document.redactions == [Self.redaction])
        #expect(document.isDocumentEdited)
    }

    @Test func undoingEveryChangeLeavesTheDocumentUnedited() throws {
        let document = ImageDocument()
        try document.read(from: Self.pngData(width: 8, height: 8), ofType: UTType.png.identifier)
        let undoManager = try #require(document.undoManager)
        Self.asEvent { document.redactionList.add(Self.redaction) }
        Self.asEvent { document.redactionList.removeAllRedactions() }

        Self.asEvent { undoManager.undo() }
        #expect(document.redactions == [Self.redaction])
        #expect(document.isDocumentEdited)

        Self.asEvent { undoManager.undo() }
        #expect(document.redactions.isEmpty)
        #expect(document.isDocumentEdited == false)
        #expect(undoManager.canUndo == false)

        Self.asEvent { undoManager.redo() }
        #expect(document.redactions == [Self.redaction])
        #expect(document.isDocumentEdited)
    }

    @Test func undoingPastASaveMarksTheDocumentEdited() throws {
        let document = ImageDocument()
        try document.read(from: Self.pngData(width: 8, height: 8), ofType: UTType.png.identifier)
        let undoManager = try #require(document.undoManager)
        Self.asEvent { document.redactionList.add(Self.redaction) }
        // what NSDocument does after saving
        document.updateChangeCount(withToken: document.changeCountToken(for: .saveOperation), for: .saveOperation)
        #expect(document.isDocumentEdited == false)

        Self.asEvent { undoManager.undo() }
        #expect(document.isDocumentEdited)

        Self.asEvent { undoManager.redo() }
        #expect(document.isDocumentEdited == false)
    }

    @Test func changesInTheSameEventAreUndoneTogether() throws {
        let document = ImageDocument()
        try document.read(from: Self.pngData(width: 8, height: 8), ofType: UTType.png.identifier)
        let undoManager = try #require(document.undoManager)

        Self.asEvent {
            document.redactionList.add(Self.redaction)
            document.redactionList.add(Self.redaction)
        }
        Self.asEvent { undoManager.undo() }

        #expect(document.redactions.isEmpty)
        #expect(document.isDocumentEdited == false)
    }

    @Test func readingAgainRemovesRedactionsWithoutMarkingTheDocumentEdited() throws {
        let document = ImageDocument()
        try document.read(from: Self.pngData(width: 8, height: 8), ofType: UTType.png.identifier)
        Self.asEvent { document.redactionList.add(Self.redaction) }

        try Self.asEvent {
            try document.read(from: Self.pngData(width: 8, height: 8), ofType: UTType.png.identifier)
        }

        #expect(document.redactions.isEmpty)
        #expect(document.undoManager?.canUndo == false)
        #expect(document.isDocumentEdited == false)
    }

    @Test func autosaveAndVersionsAreOff() {
        #expect(ImageDocument.autosavesInPlace == false)
        #expect(ImageDocument.autosavesDrafts == false)
        #expect(ImageDocument.preservesVersions == false)
    }

    @Test func writingFailsUntilSavingIsSupported() {
        let document = ImageDocument()

        #expect(throws: CocoaError.self) {
            try document.data(ofType: UTType.png.identifier)
        }
    }

    @Test(.timeLimit(.minutes(1)))
    func makingWindowControllersAddsAnEditorWindowForTheDocument() async throws {
        Container.shared.textDetector.register { StubTextDetector() }
        let document = ImageDocument()
        try document.read(from: Self.pngData(width: 8, height: 8), ofType: UTType.png.identifier)

        document.makeWindowControllers()

        let windowController = try #require(document.windowControllers.first as? EditorWindowController)
        #expect(document.windowControllers.count == 1)
        #expect(windowController.document === document)
        #expect(windowController.shouldCloseDocument)
        let canvas = try #require((windowController.window?.contentView as? NSScrollView)?.documentView as? EditorCanvasView)
        #expect(canvas.imageView.image === document.image)
        // the Undo and Redo menu items go to the window's undo manager
        #expect(windowController.window?.undoManager === document.undoManager)

        // text detection starts on its own, and finishes later
        while canvas.recognizedTextObservations == nil { await Task.yield() }
        #expect(canvas.recognizedTextObservations?.map(\.string) == ["text"])

        document.close()
    }

    // the closure is what closes the window: the close button, the window itself, or the document
    @Test(.timeLimit(.minutes(1)), arguments: [
        { $0.windowControllers.first?.window?.performClose(nil) },
        { $0.windowControllers.first?.window?.close() },
        { $0.close() },
    ] as [@MainActor @Sendable (ImageDocument) -> Void])
    func closingTheWindowCancelsTextDetection(close: @MainActor @Sendable (ImageDocument) -> Void) async throws {
        let detector = SpyTextDetector()
        Container.shared.textDetector.register { detector }
        let document = ImageDocument()
        try document.read(from: Self.pngData(width: 8, height: 8), ofType: UTType.png.identifier)
        document.makeWindowControllers()
        for await _ in detector.recognitionStarts { break }

        close(document)

        // this only ends without a value if the test runs out of time
        var cancellations = detector.recognitionCancellations.makeAsyncIterator()
        #expect(await cancellations.next() != nil)
    }

    /// Makes a change the way that handling an event does. The undo manager puts all of an event's changes together, and
    /// only finishes at the end of the event.
    private static func asEvent(_ change: () throws -> Void) rethrows {
        try change()
        RunLoop.main.run(until: Date())
    }

    private static let redaction = Redaction(rgb: RGB(hex: 0x000000), parts: [
        .shape(Shape(
            bottomLeft: CGPoint(x: 0, y: 4),
            bottomRight: CGPoint(x: 4, y: 4),
            topLeft: CGPoint(x: 0, y: 0),
            topRight: CGPoint(x: 4, y: 0)
        )),
    ])

    static func pngData(width: Int, height: Int) throws -> Data {
        let bitmap = try #require(NSBitmapImageRep(
            bitmapDataPlanes: nil,
            pixelsWide: width,
            pixelsHigh: height,
            bitsPerSample: 8,
            samplesPerPixel: 4,
            hasAlpha: true,
            isPlanar: false,
            colorSpaceName: .deviceRGB,
            bytesPerRow: 0,
            bitsPerPixel: 0
        ))
        return try #require(bitmap.representation(using: .png, properties: [:]))
    }
}
#endif
