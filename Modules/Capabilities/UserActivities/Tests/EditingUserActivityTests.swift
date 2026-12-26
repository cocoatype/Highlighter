//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Foundation
import Testing

#if canImport(UIKit)
import UIKit
#endif

import DesignSystem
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

    @Test
    func initWithUserActivityRestoresRedactionsSavedByUIKit() throws {
        let userActivity = NSUserActivity(activityType: "com.cocoatype.Highlighter.editing")
        // the PathRedaction fixture from the Redactions module
        let redactionData = try #require(Data(base64Encoded: """
            YnBsaXN0MDDSAQIDBFVjb2xvclVwYXRoc08RAYxicGxpc3QwMNQBAgMEBQYHClgkdmVyc2lvblkkYXJjaGl2ZXJUJHRvcFgkb2JqZWN0cxIAAYagXxAPTlNLZXllZEFyY2hpdmVy0QgJVHJvb3SAAaMLDBxVJG51bGzYDQ4PEBESExQVFhcYGRoYG18QFVVJQ29sb3JDb21wb25lbnRDb3VudFdVSUdyZWVuVlVJQmx1ZVdVSUFscGhhVU5TUkdCViRjbGFzc1VVSVJlZFxOU0NvbG9yU3BhY2UQBCI/AAAAIj6AAAAiP4AAAEoxIDAuNSAwLjI1gAIQAtMdHh8gISNaJGNsYXNzbmFtZVgkY2xhc3Nlc1skY2xhc3NoaW50c1dVSUNvbG9yoiAiWE5TT2JqZWN0oSRXTlNDb2xvcgAIABEAGgAkACkAMgA3AEkATABRAFMAVwBdAG4AhgCOAJUAnQCjAKoAsAC9AL8AxADJAM4A2QDbAN0A5ADvAPgBBAEMAQ8BGAEaAAAAAAAAAgEAAAAAAAAAJQAAAAAAAAAAAAAAAAAAASKhBU8RA55icGxpc3QwMNQBAgMEBQYHClgkdmVyc2lvblkkYXJjaGl2ZXJUJHRvcFgkb2JqZWN0cxIAAYagXxAPTlNLZXllZEFyY2hpdmVy0QgJVHJvb3SAAaULDCYqMlUkbnVsbN4NDg8QERITFBUWFxgZGhsbHR4fICEiIx8kIiIlXxAjVUlCZXppZXJQYXRoSGFzQ29udGludW91c0Nvcm5lcnNLZXlfEBxVSUJlemllclBhdGhJc1JvdW5kZWRSZWN0S2V5XxAZVUlCZXppZXJQYXRoTWl0ZXJMaW1pdEtleV8QHFVJQmV6aWVyUGF0aExpbmVKb2luU3R5bGVLZXlfEBtVSUJlemllclBhdGhDb3JuZXJSYWRpdXNLZXlfEBlVSUJlemllclBhdGhDR1BhdGhEYXRhS2V5ViRjbGFzc18QGVVJQmV6aWVyUGF0aENvcm5lck1hc2tLZXlfEBhVSUJlemllclBhdGhMaW5lV2lkdGhLZXlfEBxVSUJlemllclBhdGhMaW5lRGFzaFBoYXNlS2V5XxAXVUlCZXppZXJQYXRoRmxhdG5lc3NLZXlfEBtVSUJlemllclBhdGhMaW5lQ2FwU3R5bGVLZXlfECNVSUJlemllclBhdGhMaW5lRGFzaFBhdHRlcm5Db3VudEtleV8QIlVJQmV6aWVyUGF0aFVzZXNFdmVuT2RkRmlsbFJ1bGVLZXkICCJBIAAAEAIiAAAAAIACgAQQACJBoAAAIj8ZmZoJ0icTKClXTlMuZGF0YU8QYAAAAAABAAAAAAAgQQAAIEEBAAAAAQAAAAAAcEEAAEBBAgAAAAIAAAAAAKBBAABgQQAAyEEAAGBBAgAAAAIAAAAAAPBBAABgQQAAIEIAAHBBAQAAAAEAAAAAAEhCAACAQYAD0issLS5aJGNsYXNzbmFtZVgkY2xhc3Nlc11OU011dGFibGVEYXRhoy8wMV1OU011dGFibGVEYXRhVk5TRGF0YVhOU09iamVjdNIrLDM0XFVJQmV6aWVyUGF0aKI1MVxVSUJlemllclBhdGgACAARABoAJAApADIANwBJAEwAUQBTAFkAXwB8AKIAwQDdAPwBGgE2AT0BWQF0AZMBrQHLAfECFgIXAhgCHQIfAiQCJgIoAioCLwI0AjUCOgJCAqUCpwKsArcCwALOAtIC4ALnAvAC9QMCAwUAAAAAAAACAQAAAAAAAAA2AAAAAAAAAAAAAAAAAAADEgAIAA0AEwAZAakBqwAAAAAAAAIBAAAAAAAAAAYAAAAAAAAAAAAAAAAAAAVN
            """))
        userActivity.userInfo = ["EditingUserActivity.redactionsKey2": [redactionData]]

        let activity = try #require(EditingUserActivity(userActivity: userActivity))

        let redaction = try #require(activity.redactions?.first)
        #expect(activity.redactions?.count == 1)
        #expect(redaction.rgb == RGB(red: 1, green: 0.5, blue: 0.25, alpha: 1))
        #expect(redaction.parts.count == 1)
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
