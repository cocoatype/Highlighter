//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Foundation
import Testing

#if canImport(UIKit)
import UIKit
#endif

import Redactions

@testable import UserActivities

struct EditingUserActivityTests {
    @Test
    func initStoresValuesInUserInfo() {
        let activity = EditingUserActivity(
            assetLocalIdentifier: "asset",
            imageBookmarkData: Data([1, 2]),
            imageData: Data([3, 4])
        )

        #expect(activity.activityType == "com.cocoatype.Highlighter.editing")
        #expect(activity.userInfo?["EditingUserActivity.assetLocalIdentifierKey"] as? String == "asset")
        #expect(activity.userInfo?["EditingUserActivity.imageBookmarkDataKey"] as? Data == Data([1, 2]))
        #expect(activity.userInfo?["EditingUserActivity.imageDataKey"] as? Data == Data([3, 4]))
    }

    @Test
    func settingImageDataUpdatesUserInfo() {
        let activity = EditingUserActivity()

        activity.imageData = Data([3, 4])

        #expect(activity.userInfo?["EditingUserActivity.imageDataKey"] as? Data == Data([3, 4]))
    }

    @Test
    func initWithUserActivityRestoresValues() throws {
        let userActivity = NSUserActivity(activityType: "com.cocoatype.Highlighter.editing")
        userActivity.userInfo = [
            "EditingUserActivity.assetLocalIdentifierKey": "asset",
            "EditingUserActivity.imageBookmarkDataKey": Data([1, 2]),
            "EditingUserActivity.imageDataKey": Data([3, 4]),
        ]

        let activity = try #require(EditingUserActivity(userActivity: userActivity))

        #expect(activity.assetLocalIdentifier == "asset")
        #expect(activity.imageBookmarkData == Data([1, 2]))
        #expect(activity.imageData == Data([3, 4]))
        #expect(activity.redactions == nil)
    }

    #if canImport(UIKit)
    @Test
    func redactionsRoundTripThroughUserInfo() throws {
        let stroke = UIBezierPath()
        stroke.flatness = 0.5 // archived as a Float, so the default of 0.6 doesn't compare equal afterward
        stroke.move(to: CGPoint(x: 10, y: 10))
        stroke.addLine(to: CGPoint(x: 50, y: 16))
        let redaction = Redaction(color: .black, parts: [.path(RedactionPath(stroke))])

        let activity = EditingUserActivity(redactions: [redaction])
        let restored = try #require(EditingUserActivity(userActivity: activity))

        let redactionsData = try #require(activity.userInfo?["EditingUserActivity.redactionsKey2"] as? [Data])
        #expect(redactionsData.count == 1)
        #expect(restored.redactions == [redaction])
    }
    #endif

    @Test
    func initWithIncorrectActivityType() {
        let userActivity = NSUserActivity(activityType: "com.example.bad")

        #expect(EditingUserActivity(userActivity: userActivity) == nil)
    }
}
