//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

/// Shows the paywall from anywhere in the AppKit app that has a window.
@MainActor
public protocol PaywallPresenter {
    /// Shows the paywall as a sheet on `window`. Does nothing if the window is already showing it.
    func presentPaywall(in window: NSWindow)
}
#endif
