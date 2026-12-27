//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit
import Testing
import UniformTypeIdentifiers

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
import Rendering

@testable import Documents

@MainActor @Suite(.container)
struct ShareItemTests {
    private let defaults = StubDefaultsProvider()
    private let service = NSSharingService(title: "", image: NSImage(), alternateImage: nil) {}

    init() {
        Container.shared.defaults.register { [defaults] in defaults }
        Container.shared.logger.register { StubLogger() }
        Container.shared.textDetector.register { StubTextDetector() }
    }

    // MARK: Contents

    @Test(arguments: [
        (UTType.png, UTType.png),
        (.jpeg, .jpeg),
        // this can't be written, as when saving
        (.heic, .png),
    ])
    func onlyTheRedactedImageIsShared(documentType: UTType, sharedType: UTType) async throws {
        let document = try makeDocument(type: documentType)
        document.fileURL = URL(fileURLWithPath: "/secret name.png")
        document.redactionList.add(Self.redaction)

        let itemProvider = try sharedItemProvider(from: document)

        #expect(itemProvider.registeredTypeIdentifiers == [sharedType.identifier])
        #expect(itemProvider.suggestedName == "Redacted Image")
        let bitmap = try #require(NSBitmapImageRep(data: await data(from: itemProvider, type: sharedType)))
        #expect(bitmap.pixelsWide == 80)
        #expect(bitmap.pixelsHigh == 40)
        #expect(try brightness(of: bitmap, x: 10) < 0.1)
        #expect(try brightness(of: bitmap, x: 70) > 0.9)
    }

    @Test func redactionsAddedAfterOpeningTheDocumentAreShared() async throws {
        let document = try makeDocument(type: .png)
        _ = try sharedItemProvider(from: document)
        document.redactionList.add(Self.redaction)

        let data = try await data(from: sharedItemProvider(from: document), type: .png)

        #expect(try brightness(of: #require(NSBitmapImageRep(data: data)), x: 10) < 0.1)
    }

    @Test func failingToRenderSharesNothing() async throws {
        let renderer = Container.shared.renderer()
        Container.shared.renderer.register {
            StubCallbackPhotoRenderer(renderer: renderer) { throw PhotoRenderError.noResultImage }
        }
        let itemProvider = try sharedItemProvider(from: makeDocument(type: .png))

        await #expect(throws: (any Error).self) {
            try await data(from: itemProvider, type: .png)
        }
        #expect(defaults.value(for: Keys.numberOfSaves) == 0)
    }

    @Test func documentsWithoutAnImageShareNothing() throws {
        let document = ImageDocument()
        document.makeWindowControllers()
        let item = try shareItem(for: document)

        #expect(item.delegate?.items(for: item).isEmpty == true)
    }

    // the item passes messages from its picker on to its delegate, so clicking it hangs if that's the item itself
    @Test func theItemIsNotItsOwnDelegate() throws {
        let item = try shareItem(for: makeDocument(type: .png))

        #expect(item.delegate != nil)
        #expect(item.delegate !== item)
    }

    // MARK: Counting

    @Test func sharingIsOnlyCountedOnceItSucceeds() throws {
        let document = try makeDocument(type: .png)
        let item = try shareItem(for: document)
        let picker = NSSharingServicePicker(items: [])
        let delegate = try #require(item.delegate?.sharingServicePicker?(picker, delegateFor: service))

        _ = item.delegate?.items(for: item)
        delegate.sharingService?(service, willShareItems: [])
        delegate.sharingService?(service, didFailToShareItems: [], error: CocoaError(.userCancelled))
        #expect(defaults.value(for: Keys.numberOfSaves) == 0)
        #expect(document.ratingsPromptTask == nil)

        delegate.sharingService?(service, didShareItems: [])
        #expect(defaults.value(for: Keys.numberOfSaves) == 1)
        #expect(document.ratingsPromptTask != nil)
        document.close()
    }

    // MARK: Helpers

    /// Covers the left half of the image.
    private static let redaction = Redaction(rgb: RGB(hex: 0x000000), parts: [
        .shape(Shape(
            bottomLeft: CGPoint(x: 0, y: 40),
            bottomRight: CGPoint(x: 40, y: 40),
            topLeft: CGPoint(x: 0, y: 0),
            topRight: CGPoint(x: 40, y: 0)
        )),
    ])

    /// A document with a white image and an editor window.
    private func makeDocument(type: UTType) throws -> ImageDocument {
        let context = try #require(CGContext(
            data: nil,
            width: 80,
            height: 40,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        ))
        context.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
        context.fill(CGRect(x: 0, y: 0, width: 80, height: 40))
        let image = try #require(context.makeImage())
        let data = try #require(NSBitmapImageRep(cgImage: image).representation(using: .png, properties: [:]))

        let document = ImageDocument()
        try document.read(from: data, ofType: type.identifier)
        document.fileType = type.identifier
        document.makeWindowControllers()
        return document
    }

    private func shareItem(for document: ImageDocument) throws -> ShareItem {
        let items = try #require(document.windowControllers.first?.window?.toolbar?.items)
        return try #require(items.compactMap { $0 as? ShareItem }.first)
    }

    private func sharedItemProvider(from document: ImageDocument) throws -> NSItemProvider {
        let item = try shareItem(for: document)
        let items = try #require(item.delegate?.items(for: item))
        #expect(items.count == 1)
        return try #require(items.first as? NSItemProvider)
    }

    private func data(from itemProvider: NSItemProvider, type: UTType) async throws -> Data {
        try await withCheckedThrowingContinuation { continuation in
            _ = itemProvider.loadDataRepresentation(forTypeIdentifier: type.identifier) { data, error in
                if let data {
                    continuation.resume(returning: data)
                } else {
                    continuation.resume(throwing: error ?? CocoaError(.featureUnsupported))
                }
            }
        }
    }

    private func brightness(of bitmap: NSBitmapImageRep, x: Int) throws -> CGFloat {
        try #require(bitmap.colorAt(x: x, y: 20)?.usingColorSpace(.deviceRGB)).brightnessComponent
    }
}
#endif
