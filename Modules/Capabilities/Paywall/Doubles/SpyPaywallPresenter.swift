//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

import Paywall

@MainActor
public final class SpyPaywallPresenter: PaywallPresenter {
    public init() {}

    public private(set) var windows = [NSWindow]()

    public func presentPaywall(in window: NSWindow) {
        windows.append(window)
    }
}
#endif
