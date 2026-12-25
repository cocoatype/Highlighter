//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Logging

/// Ignores events. Unlike `SpyLogger`, it's available on every OS version the tests run on.
public struct StubLogger: Logger {
    public init() {}

    public func log(_ event: Event) {}
}
