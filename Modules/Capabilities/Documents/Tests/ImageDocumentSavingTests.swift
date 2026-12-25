//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit
import ImageIO
import Testing
import UniformTypeIdentifiers

import FactoryKit
import FactoryTesting

import Defaults
import DefaultsDoubles
import DesignSystem
import Geometry
import LoggingDoubles
import Redactions
import Rendering

@testable import Documents
@testable import Logging

@MainActor @Suite(.container)
struct ImageDocumentSavingTests {
    private let directory: URL
    private let defaults = StubDefaultsProvider()

    init() throws {
        directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        Container.shared.defaults.register { [defaults] in defaults }
        Container.shared.logger.register { StubLogger() }
    }

    // MARK: Contents

    @Test(arguments: [UTType.png, .jpeg], [CGImagePropertyOrientation.up, .right, .downMirrored])
    func savedFilesOnlyContainTheRedactedImage(type: UTType, orientation: CGImagePropertyOrientation) async throws {
        defer { removeDirectory() }
        let (document, url) = try openDocument(type: type, orientation: orientation)
        let uprightSize = try #require(document.image?.size)
        document.redactionList.add(Self.redaction(covering: CGRect(x: 0, y: 0, width: 40, height: 40)))

        try await document.save(to: url, ofType: type.identifier, for: .saveOperation)

        let source = try #require(CGImageSourceCreateWithURL(url as CFURL, nil))
        let image = try #require(CGImageSourceCreateImageAtIndex(source, 0, nil))
        #expect(CGImageSourceGetType(source) == type.identifier as CFString)
        #expect(CGImageSourceGetCount(source) == 1)
        #expect(CGSize(width: image.width, height: image.height) == uprightSize)

        let bitmap = NSBitmapImageRep(cgImage: image)
        #expect(try redComponent(of: bitmap, x: 20, y: 20) < 0.1)
        #expect(try redComponent(of: bitmap, x: 100, y: 100) > 0.9)

        // the original has a thumbnail and a description. ImageIO returns the whole image if there's no thumbnail.
        let thumbnail = NSBitmapImageRep(cgImage: try #require(CGImageSourceCreateThumbnailAtIndex(source, 0, nil)))
        #expect(try redComponent(of: thumbnail, x: thumbnail.pixelsWide / 20, y: thumbnail.pixelsHigh / 20) < 0.1)
        let properties = try #require(CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any])
        #expect(properties[kCGImagePropertyOrientation] as? UInt32 ?? 1 == 1)
        let tiffProperties = properties[kCGImagePropertyTIFFDictionary] as? [CFString: Any]
        #expect(tiffProperties?[kCGImagePropertyTIFFImageDescription] == nil)
    }

    @Test func savingAsKeepsTheOriginalFileAndMovesTheDocument() async throws {
        defer { removeDirectory() }
        let (document, url) = try openDocument(type: .png)
        let original = try Data(contentsOf: url)
        document.redactionList.add(Self.redaction)
        let copyURL = directory.appendingPathComponent("copy.jpeg")

        try await document.save(to: copyURL, ofType: UTType.jpeg.identifier, for: .saveAsOperation)

        #expect(try Data(contentsOf: url) == original)
        #expect(document.fileURL?.lastPathComponent == "copy.jpeg")
        #expect(document.fileType == UTType.jpeg.identifier)
        #expect(document.isDocumentEdited == false)
        let source = try #require(CGImageSourceCreateWithURL(copyURL as CFURL, nil))
        #expect(CGImageSourceGetType(source) == UTType.jpeg.identifier as CFString)
    }

    @Test func redactionsAddedWhileSavingAreSaved() async throws {
        defer { removeDirectory() }
        let (document, url) = try openDocument(type: .png)
        let redactionList = document.redactionList
        let renderer = Container.shared.renderer()
        Container.shared.renderer.register {
            StubPhotoRenderer(renderer: renderer) { @MainActor in
                guard redactionList.redactions.isEmpty else { return }
                redactionList.add(Self.redaction)
            }
        }

        try await document.save(to: url, ofType: UTType.png.identifier, for: .saveOperation)

        let bitmap = try #require(try NSBitmapImageRep(data: Data(contentsOf: url)))
        #expect(try redComponent(of: bitmap, x: 20, y: 20) < 0.1)
        #expect(document.isDocumentEdited == false)
    }

    @Test func dataIsOnlyAvailableWhileSaving() throws {
        defer { removeDirectory() }
        let (document, _) = try openDocument(type: .png)

        #expect(throws: CocoaError.self) {
            try document.data(ofType: UTType.png.identifier)
        }
    }

    // MARK: Failures

    @Test func failingToRenderLeavesTheFileAndEditedState() async throws {
        defer { removeDirectory() }
        let (document, url) = try openDocument(type: .png)
        let original = try Data(contentsOf: url)
        document.redactionList.add(Self.redaction)
        let renderer = Container.shared.renderer()
        Container.shared.renderer.register {
            StubPhotoRenderer(renderer: renderer) { throw PhotoRenderError.noResultImage }
        }

        await #expect(throws: PhotoRenderError.self) {
            try await document.save(to: url, ofType: UTType.png.identifier, for: .saveOperation)
        }

        #expect(try Data(contentsOf: url) == original)
        #expect(document.isDocumentEdited)
        #expect(defaults.value(for: Keys.numberOfSaves) == 0)
    }

    @Test func failingToWriteLeavesTheEditedState() async throws {
        defer { removeDirectory() }
        let (document, _) = try openDocument(type: .png)
        document.redactionList.add(Self.redaction)
        let missingURL = directory.appendingPathComponent("missing/image.png")

        await #expect(throws: (any Error).self) {
            try await document.save(to: missingURL, ofType: UTType.png.identifier, for: .saveAsOperation)
        }

        #expect(document.isDocumentEdited)
        #expect(document.fileURL?.lastPathComponent == "image.png")
        #expect(defaults.value(for: Keys.numberOfSaves) == 0)
    }

    // MARK: Counting

    @available(macOS 15.0, *)
    @Test(arguments: [
        (NSDocument.SaveOperationType.saveOperation, ExportStyle.inPlace),
        (.saveAsOperation, .copy),
    ])
    func successfulSavesAreCounted(operation: NSDocument.SaveOperationType, style: ExportStyle) async throws {
        defer { removeDirectory() }
        let (document, url) = try openDocument(type: .png)
        let logger = SpyLogger()
        Container.shared.logger.register { logger }

        try await document.save(to: url, ofType: UTType.png.identifier, for: operation)

        #expect(defaults.value(for: Keys.numberOfSaves) == 1)
        let event = ActivationMilestone.firstExport(style: style).event
        #expect(logger.loggedEvents.map(\.name) == [event.name])
        #expect(logger.loggedEvents.map(\.info) == [event.info])
    }

    // MARK: Types

    @Test func savesTheTypesThatCatalystDoes() {
        let types = [UTType.png.identifier, UTType.jpeg.identifier]

        #expect(ImageDocument().writableTypes(for: .saveOperation) == types)
        #expect(ImageDocument().writableTypes(for: .saveAsOperation) == types)
    }

    @Test(arguments: [(UTType.png, true), (.jpeg, true), (.heic, false), (.tiff, false)])
    func otherTypesAreSavedAsNewFiles(type: UTType, isWritable: Bool) {
        let document = ImageDocument()
        document.fileType = type.identifier

        #expect(document.isFileTypeWritable == isWritable)
        #expect(document.validateUserInterfaceItem(
            NSMenuItem(title: "", action: #selector(NSDocument.save(_:)), keyEquivalent: "")
        ))
    }

    // MARK: Helpers

    /// Opens a red image that has a description and thumbnail in its metadata.
    private func openDocument(
        type: UTType,
        orientation: CGImagePropertyOrientation = .up
    ) throws -> (ImageDocument, URL) {
        let context = try #require(CGContext(
            data: nil,
            width: 300,
            height: 200,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        ))
        context.setFillColor(red: 1, green: 0, blue: 0, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: 300, height: 200))

        let url = directory.appendingPathComponent("image").appendingPathExtension(for: type)
        let destination = try #require(CGImageDestinationCreateWithURL(
            url as CFURL,
            type.identifier as CFString,
            1,
            nil
        ))
        CGImageDestinationAddImage(destination, try #require(context.makeImage()), [
            kCGImageDestinationEmbedThumbnail: true,
            kCGImagePropertyOrientation: orientation.rawValue,
            kCGImagePropertyTIFFDictionary: [kCGImagePropertyTIFFImageDescription: "secret"],
        ] as CFDictionary)
        #expect(CGImageDestinationFinalize(destination))

        return (try ImageDocument(contentsOf: url, ofType: type.identifier), url)
    }

    private func removeDirectory() {
        try? FileManager.default.removeItem(at: directory)
    }

    private func redComponent(of bitmap: NSBitmapImageRep, x: Int, y: Int) throws -> CGFloat {
        try #require(bitmap.colorAt(x: x, y: y)).redComponent
    }

    private static let redaction = redaction(covering: CGRect(x: 0, y: 0, width: 40, height: 40))

    private static func redaction(covering rect: CGRect) -> Redaction {
        Redaction(rgb: RGB(hex: 0x000000), parts: [
            .shape(Shape(
                bottomLeft: CGPoint(x: rect.minX, y: rect.maxY),
                bottomRight: CGPoint(x: rect.maxX, y: rect.maxY),
                topLeft: CGPoint(x: rect.minX, y: rect.minY),
                topRight: CGPoint(x: rect.maxX, y: rect.minY)
            )),
        ])
    }
}
#endif
