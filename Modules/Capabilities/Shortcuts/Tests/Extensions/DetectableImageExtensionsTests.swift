//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Foundation
import ImageIO
import Testing

#if canImport(UIKit)
import UIKit
#endif

import Detections

@testable import Shortcuts

struct DetectableImageExtensionsTests {
    @Test(arguments: 1...8 as ClosedRange<UInt32>)
    func readsOrientation(rawOrientation: UInt32) throws {
        let data = try SampleImage.data(
            type: .jpeg,
            width: 40,
            height: 20,
            properties: [kCGImagePropertyOrientation: rawOrientation]
        )

        let image = try #require(DetectableImage(data: data))

        #expect(image.orientation.rawValue == rawOrientation)
        #expect(image.cgImage.width == 40)
        #expect(image.cgImage.height == 20)

        #if canImport(UIKit)
        let uiKitImage = try DetectableImage(#require(UIImage(data: data)))
        #expect(image.orientation == uiKitImage.orientation)
        #expect(image.cgImage.width == uiKitImage.cgImage.width)
        #expect(image.cgImage.height == uiKitImage.cgImage.height)
        #endif
    }

    @Test func isUprightWithoutOrientation() throws {
        let image = try #require(DetectableImage(data: SampleImage.data()))
        #expect(image.orientation == .up)
    }

    @Test func usesPixelsForHighResolutionImages() throws {
        let data = try SampleImage.data(
            width: 40,
            height: 20,
            properties: [kCGImagePropertyDPIWidth: 144, kCGImagePropertyDPIHeight: 144]
        )

        let image = try #require(DetectableImage(data: data))

        #expect(image.cgImage.width == 40)
        #expect(image.cgImage.height == 20)
    }

    @Test(arguments: [Data(), Data("not an image".utf8)])
    func isNilWithoutImage(data: Data) {
        #expect(DetectableImage(data: data) == nil)
    }
}
