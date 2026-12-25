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
    // only the main actor uses this until it's released
    nonisolated(unsafe) private let pasteboard = NSPasteboard.withUniqueName()

    init() {
        pasteboard.clearContents()
        nonisolated(unsafe) let pasteboard = pasteboard
        Container.shared.pasteboard.register { pasteboard }
    }

    deinit {
        pasteboard.releaseGlobally()
    }

    @Test(arguments: [NSBitmapImageRep.FileType.png, .tiff, .jpeg])
    func copiedImagesOpenInUnsavedDocuments(fileType: NSBitmapImageRep.FileType) throws {
        let (type, data) = try Self.image(as: fileType)
        pasteboard.setData(data, forType: type)
        #expect(ClipboardDocumentOpener().canOpenDocument)

        let document = try #require(try ClipboardDocumentOpener().makeDocument())

        #expect(document.image?.size == NSSize(width: 40, height: 20))
        #expect(document.isDocumentEdited)
        #expect(document.fileURL == nil)
        #expect(document.fileType == UTType.png.identifier)
    }

    @Test func imagesAreFoundAmongOtherTypes() throws {
        let (type, data) = try Self.image(as: .png)
        let textItem = NSPasteboardItem()
        textItem.setString("text", forType: .string)
        let imageItem = NSPasteboardItem()
        imageItem.setString("<img>", forType: .html)
        imageItem.setData(data, forType: type)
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

    private static func image(as fileType: NSBitmapImageRep.FileType) throws -> (NSPasteboard.PasteboardType, Data) {
        let bitmap = try #require(try NSBitmapImageRep(data: ImageDocumentTests.pngData(width: 40, height: 20)))
        let type: UTType = switch fileType {
        case .jpeg: .jpeg
        case .tiff: .tiff
        default: .png
        }
        let data = try #require(bitmap.representation(using: fileType, properties: [:]))
        return (NSPasteboard.PasteboardType(type.identifier), data)
    }
}
#endif
