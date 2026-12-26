//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

/// Tells someone in the AppKit app that a feature has to be purchased.
@MainActor
public protocol UnpurchasedAlertPresenter {
    /// Shows the alert as a sheet on `window`. Learn More runs the feature's `learnMoreAction`, or shows the
    /// paywall in the same window if it doesn't have one.
    func presentAlert(for feature: UnpurchasedFeature, in window: NSWindow)
}
#endif
