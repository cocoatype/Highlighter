//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics
import ImageIO
import Testing
import UniformTypeIdentifiers

#if canImport(UIKit)
import UIKit
#endif

@testable import Exporting

struct ImageEncoderTests {
    @Test(arguments: [UTType.jpeg, .png, .heic])
    func encodesAsTypeWithSameSize(type: UTType) throws {
        let data = try #require(try ImageEncoder.data(for: TestImage.make(), type: type))

        let source = try #require(CGImageSourceCreateWithData(data as CFData, nil))
        let properties = try #require(CGImageSourceCopyPropertiesAtIndex(source, 0, nil) as? [CFString: Any])
        #expect(CGImageSourceGetType(source) == type.identifier as CFString)
        #expect(CGImageSourceGetCount(source) == 1)
        #expect(properties[kCGImagePropertyPixelWidth] as? Int == TestImage.width)
        #expect(properties[kCGImagePropertyPixelHeight] as? Int == TestImage.height)
        #expect(properties[kCGImagePropertyOrientation] as? UInt32 == CGImagePropertyOrientation.up.rawValue)
    }

    @Test func unsupportedTypesHaveNoData() throws {
        #expect(try ImageEncoder.data(for: TestImage.make(), type: .plainText) == nil)
    }

    #if canImport(UIKit)
    @Test(arguments: [0.75, 0.9])
    func jpegsMatchUIKit(compressionQuality: Double) throws {
        let image = try TestImage.make()

        let data = ImageEncoder.data(for: image, type: .jpeg, compressionQuality: compressionQuality)

        #expect(data == UIImage(cgImage: image).jpegData(compressionQuality: compressionQuality))
    }

    @available(iOS 17, *)
    @Test func heicsMatchUIKit() throws {
        let image = try TestImage.make()

        let data = ImageEncoder.data(for: image, type: .heic)

        #expect(data == UIImage(cgImage: image).heicData())
    }

    /// UIKit compresses PNGs differently, so only what's in the image is the same.
    @Test func pngPixelsMatchUIKit() throws {
        let image = try TestImage.make()

        let data = try #require(ImageEncoder.data(for: image, type: .png))

        let expected = try TestImage.decode(#require(UIImage(cgImage: image).pngData()))
        let result = try TestImage.decode(data)
        #expect(result.dataProvider?.data == expected.dataProvider?.data)
        #expect(result.colorSpace == expected.colorSpace)
        #expect(result.alphaInfo == expected.alphaInfo)
    }
    #endif
}
