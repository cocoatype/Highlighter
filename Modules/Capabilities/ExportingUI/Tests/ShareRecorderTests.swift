//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Photos
import Testing
import UIKit

import FactoryKit
import FactoryTesting

import Defaults
import DefaultsDoubles

@testable import ExportingUI

@MainActor @Suite(.container)
struct ShareRecorderTests {
    @Test(arguments: [
        (UIActivity.ActivityType.message, true, 5),
        (.airDrop, true, 5),
        (nil, true, 5),
        (.message, false, 4),
        (nil, false, 4),
        (SaveCopyActivity().activityType, true, 4),
    ])
    func recordShare(activityType: UIActivity.ActivityType?, completed: Bool, expectedCount: Int) {
        let defaults = StubDefaultsProvider(numberOfSaves: 4)
        Container.shared.defaults.register { @MainActor in defaults }

        ShareRecorder().recordShare(activityType: activityType, completed: completed)

        #expect(defaults.value(for: Keys.numberOfSaves) == expectedCount)
    }

    @Test func saveActivityIsNotCountedAgain() {
        let defaults = StubDefaultsProvider(numberOfSaves: 4)
        Container.shared.defaults.register { @MainActor in defaults }
        let activity = SaveActivity(asset: PHAsset(), redactions: [])

        ShareRecorder().recordShare(activityType: activity.activityType, completed: true)

        #expect(defaults.value(for: Keys.numberOfSaves) == 4)
    }
}
