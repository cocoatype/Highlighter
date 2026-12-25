//  Created by Geoff Pado on 6/26/25.
//  Copyright © 2025 Cocoatype, LLC. All rights reserved.

import AppIntents
import ImageIO
import Testing
import UniformTypeIdentifiers

import FactoryKit
import FactoryTesting

import RenderingDoubles

@testable import Shortcuts

@Suite(.container)
struct ShortcutsRedactExporterTests {
    @available(iOS 17, *)
    @Test(arguments: [
        (UTType.png, OutputFormat.matchInput, UTType.png),
        (.jpeg, .matchInput, .jpeg),
        (.heic, .matchInput, .heic),
        (.png, .png, .png),
        (.jpeg, .png, .png),
        (.heic, .png, .png),
        (.png, .jpeg, .jpeg),
        (.jpeg, .jpeg, .jpeg),
        (.heic, .jpeg, .jpeg),
        (.png, .heic, .heic),
        (.jpeg, .heic, .heic),
        (.heic, .heic, .heic),
    ]) func export(
        inputType: UTType,
        outputFormat: OutputFormat,
        expectedType: UTType
    ) async throws {
        Container.shared.renderer.register { StubPhotoRenderer() }
        let exporter = ShortcutsRedactExporter()

        let inputData = try SampleImage.data(type: inputType)
        let inputFile = IntentFile(data: inputData, filename: "image")
        let outputFile = try await exporter.export(
            inputFile,
            redactions: [],
            outputFormat: outputFormat
        )

        let pathExtension = (outputFile.filename as NSString).pathExtension
        #expect(pathExtension == expectedType.preferredFilenameExtension)

        let outputType = try #require(CGImageSource.create(outputFile.data)?.type)
        #expect(outputType == expectedType)
    }
}
