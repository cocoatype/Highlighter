//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Testing
import UIKit

import FactoryKit
import FactoryTesting

import Exporting
import Rendering
import RenderingDoubles

@testable import ExportingUI

@Suite(.container)
struct ExportingPreparerExtensionsTests {
    @Test func imagesKeepTheirOrientationAndScale() async throws {
        let renderer = SpyPhotoRenderer()
        Container.shared.renderer.register { renderer }
        let cgImage = try #require(Self.image().cgImage)
        let image = UIImage(cgImage: cgImage, scale: 2, orientation: .right)

        _ = try await ExportingPreparer(image: image, asset: nil, redactions: []).preparedURL

        #expect(await renderer.orientation == .right)
        #expect(await renderer.scale == 2)
    }

    @Test func imagesWithoutPixelsThrow() {
        #expect(throws: PhotoRenderError.noCGImage) {
            try ExportingPreparer(image: UIImage(), asset: nil, redactions: [])
        }
    }

    private static func image() -> UIImage {
        UIGraphicsImageRenderer(size: CGSize(width: 8, height: 4)).image { context in
            context.fill(CGRect(x: 0, y: 0, width: 8, height: 4))
        }
    }
}
