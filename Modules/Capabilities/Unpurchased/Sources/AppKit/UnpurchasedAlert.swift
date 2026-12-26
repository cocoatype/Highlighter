//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit

import FactoryKit

import Defaults

/// The AppKit counterpart of `UnpurchasedAlertController`. Unlike on iOS, Learn More is always there, because there's
/// always a way to show the paywall.
@MainActor
struct UnpurchasedAlert {
    let nsAlert = NSAlert()
    private let actions: [@MainActor () -> Void]

    init(feature: UnpurchasedFeature, learnMoreAction: @escaping UnpurchasedFeature.LearnMoreAction) {
        nsAlert.messageText = Strings.title
        nsAlert.informativeText = feature.message

        nsAlert.addButton(withTitle: Strings.learnMoreButton)
        var actions = [learnMoreAction]

        if let hideFeatureKey = feature.hideFeatureKey {
            nsAlert.addButton(withTitle: Strings.hideButton)
            actions.append {
                @Injected(\.defaults) var defaults
                defaults.set(true, for: hideFeatureKey)
            }
        }

        // It's last and does nothing, so it doesn't need an action. NSAlert only gives Escape to a button named Cancel.
        nsAlert.addButton(withTitle: Strings.dismissButton).keyEquivalent = "\u{1b}"

        self.actions = actions
    }

    func respond(to response: NSApplication.ModalResponse) {
        let index = response.rawValue - NSApplication.ModalResponse.alertFirstButtonReturn.rawValue
        guard actions.indices.contains(index) else { return }
        actions[index]()
    }

    private typealias Strings = Unpurchased.Strings.UnpurchasedAlert
}
#endif
