//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit
import Testing
import UniformTypeIdentifiers

import FactoryKit
import FactoryTesting

@testable import Documents

@MainActor @Suite(.container)
final class ClipboardDocumentOpenerTests {
    private let pasteboardName = NSPasteboard.Name(UUID().uuidString)
    private var pasteboard: NSPasteboard { NSPasteboard(name: pasteboardName) }

    init() {
        pasteboard.clearContents()
        Container.shared.pasteboard.register { [pasteboardName] in NSPasteboard(name: pasteboardName) }
    }

    deinit {
        NSPasteboard(name: pasteboardName).releaseGlobally()
    }

    @Test(arguments: [(NSBitmapImageRep.FileType.png, UTType.png), (.tiff, .tiff), (.jpeg, .jpeg)])
    func copiedImagesOpenInUnsavedDocuments(fileType: NSBitmapImageRep.FileType, type: UTType) throws {
        pasteboard.setData(try Self.imageData(as: fileType), forType: NSPasteboard.PasteboardType(type.identifier))
        #expect(ClipboardDocumentOpener().canOpenDocument)

        let document = try #require(try ClipboardDocumentOpener().makeDocument())

        #expect(document.image?.size == NSSize(width: 40, height: 20))
        #expect(document.isDocumentEdited)
        #expect(document.fileURL == nil)
        #expect(document.fileType == UTType.png.identifier)
    }

    @Test func imagesAreFoundAmongOtherTypes() throws {
        let textItem = NSPasteboardItem()
        textItem.setString("text", forType: .string)
        let imageItem = NSPasteboardItem()
        imageItem.setString("<img>", forType: .html)
        imageItem.setData(try Self.imageData(as: .png), forType: .png)
        pasteboard.writeObjects([textItem, imageItem])

        #expect(ClipboardDocumentOpener().canOpenDocument)
        #expect(try ClipboardDocumentOpener().makeDocument() != nil)
    }

    @Test func otherContentsDoNotOpen() throws {
        #expect(ClipboardDocumentOpener().canOpenDocument == false)
        #expect(try ClipboardDocumentOpener().makeDocument() == nil)

        pasteboard.setString("text", forType: .string)

        #expect(ClipboardDocumentOpener().canOpenDocument == false)
        #expect(try ClipboardDocumentOpener().makeDocument() == nil)
    }

    @Test func unreadableImagesThrow() {
        pasteboard.setData(Data("not an image".utf8), forType: .png)

        #expect(throws: CocoaError.self) {
            try ClipboardDocumentOpener().makeDocument()
        }
    }

    private static func imageData(as fileType: NSBitmapImageRep.FileType) throws -> Data {
        let bitmap = try #require(try NSBitmapImageRep(data: ImageDocumentTests.pngData(width: 40, height: 20)))
        return try #require(bitmap.representation(using: fileType, properties: [:]))
    }
}
#endif
