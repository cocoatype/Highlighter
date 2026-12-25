//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import UIKit

import FactoryKit

import Defaults

/// Counts shares toward the number of saves, which decides when the review prompt and paywall appear.
@MainActor
public struct ShareRecorder {
    public init() {}

    public func recordShare(activityType: UIActivity.ActivityType?, completed: Bool) {
        guard completed else { return }

        // the app's own activities are already counted when their export succeeds
        guard activityType != .saveActivity, activityType != .saveCopyActivity else { return }

        defaults.set(defaults.value(for: Keys.numberOfSaves) + 1, for: Keys.numberOfSaves)
    }

    // MARK: Boilerplate

    @Injected(\.defaults) private var defaults
}
