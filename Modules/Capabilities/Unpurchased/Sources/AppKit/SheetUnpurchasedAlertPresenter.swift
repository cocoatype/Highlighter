//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

import FactoryKit

import Logging
import Paywall

struct SheetUnpurchasedAlertPresenter: UnpurchasedAlertPresenter {
    func presentAlert(for feature: UnpurchasedFeature, in window: NSWindow) {
        let alert = alert(for: feature, in: window)
        alert.nsAlert.beginSheetModal(for: window, completionHandler: alert.respond(to:))
        logger.log(Event(name: "UnpurchasedAlertController.viewDidAppear"))
    }

    func alert(for feature: UnpurchasedFeature, in window: NSWindow) -> UnpurchasedAlert {
        UnpurchasedAlert(feature: feature, learnMoreAction: feature.learnMoreAction ?? {
            paywallPresenter.presentPaywall(in: window)
        })
    }

    // MARK: Boilerplate

    @Injected(\.logger) private var logger
    @Injected(\.paywallPresenter) private var paywallPresenter
}
#endif
