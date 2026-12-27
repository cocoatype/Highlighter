//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if canImport(UIKit)
import Testing
import UIKit
import UniformTypeIdentifiers

@testable import Exporting

struct PhotoOutputFactoryTests {
    @Test(arguments: [UTType.jpeg, .png])
    func jpegOutputMatchesUIKit(preparedType: UTType) throws {
        let url = try Self.preparedURL(type: preparedType)
        defer { try? FileManager.default.removeItem(at: url) }

        let data = try PhotoOutputFactory.renderedData(from: url, type: .jpeg)

        #expect(data == UIImage(contentsOfFile: url.path)?.jpegData(compressionQuality: 0.75))
    }

    @available(iOS 17, *)
    @Test(arguments: [UTType.jpeg, .png])
    func heicOutputMatchesUIKit(preparedType: UTType) throws {
        let url = try Self.preparedURL(type: preparedType)
        defer { try? FileManager.default.removeItem(at: url) }

        let data = try PhotoOutputFactory.renderedData(from: url, type: .heic)

        #expect(data == UIImage(contentsOfFile: url.path)?.heicData())
    }

    @Test func missingFilesThrow() {
        #expect {
            try PhotoOutputFactory.renderedData(from: URL(fileURLWithPath: "/missing.png"), type: .jpeg)
        } throws: { error in
            guard case ExportingError.failedImageDecode = error else { return false }
            return true
        }
    }

    @Test func unexpectedTypesAreEncodedAsJPEGs() throws {
        let url = try Self.preparedURL(type: .png)
        defer { try? FileManager.default.removeItem(at: url) }

        let data = try PhotoOutputFactory.renderedData(from: url, type: .tiff)

        #expect(try data == PhotoOutputFactory.renderedData(from: url, type: .jpeg))
    }

    private static func preparedURL(type: UTType) throws -> URL {
        let url = FileManager.default.temporaryDirectory
            .appendingPathComponent(UUID().uuidString)
            .appendingPathExtension(for: type)
        try #require(try ImageEncoder.data(for: TestImage.make(), type: type, compressionQuality: 0.9)).write(to: url)
        return url
    }
}
#endif
