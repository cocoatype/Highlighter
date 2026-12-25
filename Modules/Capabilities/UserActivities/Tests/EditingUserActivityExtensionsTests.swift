//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if canImport(UIKit)
import Testing
import UIKit

@testable import UserActivities

struct EditingUserActivityExtensionsTests {
    @Test
    func imageIsDecodedAtScaleOne() throws {
        let activity = EditingUserActivity(imageData: makeImage().pngData())

        let image = try #require(activity.image)
        #expect(image.size == CGSize(width: 8, height: 4))
        #expect(image.scale == 1)
        #expect(image.imageOrientation == .up)
    }

    @Test
    func imageIsNilWithoutImageData() {
        #expect(EditingUserActivity().image == nil)
    }

    /// An image of 4×2 points at 2x, so 8×4 pixels.
    private func makeImage() -> UIImage {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 2
        return UIGraphicsImageRenderer(size: CGSize(width: 4, height: 2), format: format).image { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 4, height: 2))
        }
    }
}
#endif
