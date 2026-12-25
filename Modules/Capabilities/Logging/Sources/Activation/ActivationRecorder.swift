//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import FactoryKit

import Defaults

/// Logs each activation milestone the first time it's reached on this install.
@MainActor
public struct ActivationRecorder {
    public init() {}

    public func record(_ milestone: ActivationMilestone) {
        guard defaults.value(for: milestone.key) == false else { return }

        defaults.set(true, for: milestone.key)
        logger.log(milestone.event)
    }

    // MARK: Boilerplate

    @Injected(\.defaults) private var defaults
    @Injected(\.logger) private var logger
}
