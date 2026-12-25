//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Testing
import UIKit

import FactoryKit
import FactoryTesting

import PurchasingDoubles
import UserActivities

@testable import Editing

// See PhotoEditingViewControllerResponderTests for why this can't run on Mac Catalyst.
@MainActor @Suite(
    .container,
    .disabled(if: TestHelpers.isMacCatalyst, "PhotoEditingViewController can't be created outside an app on Mac Catalyst")
)
struct PhotoEditingViewControllerUserActivityTests {
    init() {
        Container.shared.purchaseRepository.register {
            SpyRepository(withCheese: .purchased)
        }
    }

    @Test func updateStoresImageAsPNGData() throws {
        let image = UIGraphicsImageRenderer(size: CGSize(width: 4, height: 4)).image { context in
            UIColor.red.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 4, height: 4))
        }
        let activity = EditingUserActivity()

        PhotoEditingViewController(image: image).updateUserActivityState(activity)

        let imageData = try #require(activity.imageData)
        #expect(imageData == image.pngData())
    }
}
