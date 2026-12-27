//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics
import ImageIO
import Testing
import UniformTypeIdentifiers

import FactoryKit
import FactoryTesting

import DesignSystem
import Redactions
import Rendering
import RenderingDoubles

@testable import Exporting

// serialized because every prepared image is written to the same temporary file
@Suite(.container, .serialized)
struct ExportingPreparerTests {
    private let renderer = SpyPhotoRenderer()

    init() {
        Container.shared.renderer.register { [renderer] in renderer }
    }

    @Test func rendersWithTheGivenOrientationScaleAndRedactions() async throws {
        let redactions = [Redaction(rgb: RGB(hex: 0xFF00FF), parts: [])]
        let preparer = try ExportingPreparer(
            image: TestImage.make(),
            orientation: .right,
            scale: 2,
            asset: nil,
            redactions: redactions
        )

        _ = try await preparer.preparedURL

        #expect(await renderer.orientation == .right)
        #expect(await renderer.scale == 2)
        #expect(await renderer.redactions == redactions)
    }

    @Test(arguments: [
        (UTType.jpeg, UTType.jpeg, "Redacted Image.jpeg"),
        (.png, .png, "Redacted Image.png"),
    ])
    func keepsTheTypeOfTheImage(sourceType: UTType, expectedType: UTType, expectedName: String) async throws {
        let sourceData = try #require(try ImageEncoder.data(for: TestImage.make(), type: sourceType))

        let url = try await Self.preparedURL(for: TestImage.decode(sourceData))

        let source = try #require(CGImageSourceCreateWithURL(url as CFURL, nil))
        #expect(CGImageSourceGetType(source) == expectedType.identifier as CFString)
        #expect(url.lastPathComponent == expectedName)
    }

    @Test func drawnImagesArePreparedAsPNGs() async throws {
        let url = try await Self.preparedURL(for: TestImage.make())

        let source = try #require(CGImageSourceCreateWithURL(url as CFURL, nil))
        #expect(CGImageSourceGetType(source) == UTType.png.identifier as CFString)
        #expect(url.lastPathComponent == "Redacted Image.png")
    }

    private static func preparedURL(for image: CGImage) async throws -> URL {
        try await ExportingPreparer(image: image, orientation: .up, scale: 1, asset: nil, redactions: []).preparedURL
    }
}
