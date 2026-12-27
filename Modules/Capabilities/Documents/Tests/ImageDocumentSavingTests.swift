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

    // the colors are the corners of the upright image that the redaction doesn't cover
    @Test(arguments: [UTType.png, .jpeg], [
        (CGImagePropertyOrientation.up, [CornerColor.green, .blue, .white]),
        (.right, [.red, .white, .green]),
        (.downMirrored, [.white, .red, .green]),
    ])
    func savedFilesOnlyContainTheRedactedImage(
        type: UTType,
        expectation: (orientation: CGImagePropertyOrientation, colors: [CornerColor])
    ) async throws {
        defer { removeDirectory() }
        // a screenshot from a Retina display has twice as many pixels as points
        let (document, url) = try openDocument(type: type, orientation: expectation.orientation, dpi: 144)
        document.redactionList.add(Self.redaction(covering: CGRect(x: 0, y: 0, width: 40, height: 40)))

        try await document.save(to: url, ofType: type.identifier, for: .saveOperation)

        let source = try #require(CGImageSourceCreateWithURL(url as CFURL, nil))
        let image = try #require(CGImageSourceCreateImageAtIndex(source, 0, nil))
        #expect(CGImageSourceGetType(source) == type.identifier as CFString)
        #expect(CGImageSourceGetCount(source) == 1)
        let expectedSize = expectation.orientation == .right
            ? CGSize(width: 200, height: 300)
            : CGSize(width: 300, height: 200)
        #expect(CGSize(width: image.width, height: image.height) == expectedSize)

        let bitmap = NSBitmapImageRep(cgImage: image)
        #expect(try color(of: bitmap, x: 20, y: 20) == .black)
        #expect(try uncoveredCornerColors(of: bitmap) == expectation.colors)

        // the original has a thumbnail and a description. ImageIO returns the whole image if there's no thumbnail.
        let thumbnail = NSBitmapImageRep(cgImage: try #require(CGImageSourceCreateThumbnailAtIndex(source, 0, nil)))
        #expect(try color(of: thumbnail, x: thumbnail.pixelsWide / 20, y: thumbnail.pixelsHigh / 20) == .black)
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
            StubCallbackPhotoRenderer(renderer: renderer) { @MainActor in
                guard redactionList.redactions.isEmpty else { return }
                redactionList.add(Self.redaction)
            }
        }

        try await document.save(to: url, ofType: UTType.png.identifier, for: .saveOperation)

        let bitmap = try #require(try NSBitmapImageRep(data: Data(contentsOf: url)))
        #expect(try color(of: bitmap, x: 20, y: 20) == .black)
        #expect(document.isDocumentEdited == false)
    }

    @Test func onlyTheFirstPageIsShownAndSaved() async throws {
        defer { removeDirectory() }
        let data = NSMutableData()
        let destination = try #require(CGImageDestinationCreateWithData(data, UTType.tiff.identifier as CFString, 2, nil))
        try CGImageDestinationAddImage(destination, quadrantImage(width: 40, height: 30), nil)
        try CGImageDestinationAddImage(destination, quadrantImage(width: 50, height: 70), nil)
        #expect(CGImageDestinationFinalize(destination))
        let document = ImageDocument()
        try document.read(from: data as Data, ofType: UTType.tiff.identifier)
        let url = directory.appendingPathComponent("page.png")

        try await document.save(to: url, ofType: UTType.png.identifier, for: .saveAsOperation)

        #expect(document.image?.size == NSSize(width: 40, height: 30))
        let bitmap = try #require(try NSBitmapImageRep(data: Data(contentsOf: url)))
        #expect(bitmap.pixelsWide == 40)
        #expect(bitmap.pixelsHigh == 30)
    }

    @Test func theHighestResolutionOfAPageIsKept() throws {
        defer { removeDirectory() }
        let data = NSMutableData()
        let destination = try #require(CGImageDestinationCreateWithData(data, UTType.tiff.identifier as CFString, 2, nil))
        for scale in [1, 2] {
            try CGImageDestinationAddImage(destination, quadrantImage(width: 40 * scale, height: 30 * scale), [
                kCGImagePropertyDPIWidth: 72 * scale,
                kCGImagePropertyDPIHeight: 72 * scale,
            ] as CFDictionary)
        }
        #expect(CGImageDestinationFinalize(destination))
        let document = ImageDocument()

        try document.read(from: data as Data, ofType: UTType.tiff.identifier)

        #expect(document.image?.size == NSSize(width: 40, height: 30))
        #expect(document.image?.representations.map(\.pixelsWide) == [80])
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
            StubCallbackPhotoRenderer(renderer: renderer) { throw PhotoRenderError.noResultImage }
        }

        await #expect(throws: CocoaError(.fileWriteUnknown)) {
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
        // the ratings prompt also logs an error, because the document has no window
        #expect(logger.loggedEvents.filter { $0.name == event.name }.map(\.info) == [event.info])
    }

    @available(macOS 15.0, *)
    @Test func theFirstSaveOfAnUntitledDocumentIsACopy() async throws {
        defer { removeDirectory() }
        let logger = SpyLogger()
        Container.shared.logger.register { logger }
        let document = ImageDocument()
        try document.read(from: ImageDocumentTests.pngData(width: 8, height: 8), ofType: UTType.png.identifier)
        let url = directory.appendingPathComponent("untitled.png")

        try await document.save(to: url, ofType: UTType.png.identifier, for: .saveOperation)

        let event = ActivationMilestone.firstExport(style: .copy).event
        #expect(logger.loggedEvents.filter { $0.name == event.name }.map(\.info) == [event.info])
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

    /// Opens an image that has a description and thumbnail in its metadata.
    private func openDocument(
        type: UTType,
        orientation: CGImagePropertyOrientation = .up,
        dpi: Int = 72
    ) throws -> (ImageDocument, URL) {
        let url = directory.appendingPathComponent("image").appendingPathExtension(for: type)
        let destination = try #require(CGImageDestinationCreateWithURL(
            url as CFURL,
            type.identifier as CFString,
            1,
            nil
        ))
        try CGImageDestinationAddImage(destination, quadrantImage(width: 300, height: 200), [
            kCGImageDestinationEmbedThumbnail: true,
            kCGImagePropertyDPIWidth: dpi,
            kCGImagePropertyDPIHeight: dpi,
            kCGImagePropertyOrientation: orientation.rawValue,
            kCGImagePropertyTIFFDictionary: [kCGImagePropertyTIFFImageDescription: "secret"],
        ] as CFDictionary)
        #expect(CGImageDestinationFinalize(destination))

        return (try ImageDocument(contentsOf: url, ofType: type.identifier), url)
    }

    /// An image whose quadrants are red and green on top, then blue and white on the bottom.
    private func quadrantImage(width: Int, height: Int) throws -> CGImage {
        let context = try #require(CGContext(
            data: nil,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue
        ))
        let size = CGSize(width: width / 2, height: height / 2)
        let quadrants = [
            (color: CGColor(red: 1, green: 0, blue: 0, alpha: 1), origin: CGPoint(x: 0, y: size.height)),
            (color: CGColor(red: 0, green: 1, blue: 0, alpha: 1), origin: CGPoint(x: size.width, y: size.height)),
            (color: CGColor(red: 0, green: 0, blue: 1, alpha: 1), origin: .zero),
            (color: CGColor(red: 1, green: 1, blue: 1, alpha: 1), origin: CGPoint(x: size.width, y: 0)),
        ]
        for quadrant in quadrants {
            context.setFillColor(quadrant.color)
            context.fill(CGRect(origin: quadrant.origin, size: size))
        }
        return try #require(context.makeImage())
    }

    /// The colors near each corner except for the top left: top right, bottom left, bottom right.
    private func uncoveredCornerColors(of bitmap: NSBitmapImageRep) throws -> [CornerColor] {
        let (right, bottom) = (bitmap.pixelsWide - 10, bitmap.pixelsHigh - 10)
        return try [(right, 10), (10, bottom), (right, bottom)].map { try color(of: bitmap, x: $0, y: $1) }
    }

    private func color(of bitmap: NSBitmapImageRep, x: Int, y: Int) throws -> CornerColor {
        let color = try #require(bitmap.colorAt(x: x, y: y))
        return CornerColor(
            red: color.redComponent > 0.5,
            green: color.greenComponent > 0.5,
            blue: color.blueComponent > 0.5
        )
    }

    private func removeDirectory() {
        try? FileManager.default.removeItem(at: directory)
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
