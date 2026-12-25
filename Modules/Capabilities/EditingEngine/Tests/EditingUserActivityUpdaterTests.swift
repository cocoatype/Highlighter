//  Created by Geoff Pado on 11/14/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Foundation
import Testing

import UserActivities

@testable import EditingEngine

@MainActor
struct EditingUserActivityUpdaterTests {
    @Test func updateStoresImageDataWhenThereIsNoAssetOrFile() {
        let activity = EditingUserActivity()

        EditingUserActivityUpdater(asset: nil, representedFileURL: nil, imageData: { Data([1, 2]) }, redactions: []).update(activity)

        #expect(activity.imageData == Data([1, 2]))
        #expect(activity.assetLocalIdentifier == nil)
        #expect(activity.imageBookmarkData == nil)
        #expect(activity.redactions?.isEmpty == true)
    }

    @Test func updateStoresRedactionsWithoutAnySource() {
        let activity = EditingUserActivity()

        EditingUserActivityUpdater(asset: nil, representedFileURL: nil, imageData: nil, redactions: []).update(activity)

        #expect(activity.imageData == nil)
        #expect(activity.redactions?.isEmpty == true)
    }

    @Test func updateStoresOnlyAssetIdentifierWhenThereIsAnAsset() {
        let activity = EditingUserActivity()
        var encodeCount = 0

        EditingUserActivityUpdater(
            asset: StubAsset(),
            representedFileURL: URL(fileURLWithPath: "/path"),
            imageData: {
                encodeCount += 1
                return Data([1, 2])
            },
            redactions: []
        ).update(activity)

        #expect(activity.assetLocalIdentifier == "asset")
        #expect(activity.imageBookmarkData == nil)
        #expect(activity.imageData == nil)
        #expect(activity.redactions?.isEmpty == true)
        #expect(encodeCount == 0)
    }

    @Test func updateDoesNotEncodeImageWhenThereIsAFile() {
        let activity = EditingUserActivity()
        var encodeCount = 0

        EditingUserActivityUpdater(
            asset: nil,
            representedFileURL: URL(fileURLWithPath: "/path"),
            imageData: {
                encodeCount += 1
                return Data([1, 2])
            },
            redactions: []
        ).update(activity)

        #expect(activity.imageData == nil)
        #expect(encodeCount == 0)
    }
}
