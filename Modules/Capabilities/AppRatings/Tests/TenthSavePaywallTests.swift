//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import Testing

import FactoryKit
import FactoryTesting

import DefaultsDoubles
import LoggingDoubles
import Paywall
import PaywallDoubles
import Purchasing
import PurchasingDoubles

@testable import AppRatings

@MainActor @Suite(.container)
struct TenthSavePaywallTests {
    private let paywallPresenter = SpyPaywallPresenter()

    init() {
        let paywallPresenter = paywallPresenter
        Container.shared.defaults.register { @MainActor in StubDefaultsProvider(numberOfSaves: 10) }
        Container.shared.logger.register { StubLogger() }
        Container.shared.paywallPresenter.register { paywallPresenter }
    }

    @Test func appearsInTheSavedWindow() async {
        let window = StubWindow(isVisible: true)
        await displayPrompt(purchaseState: .readyForPurchase(products: []), in: window)
        #expect(paywallPresenter.windows == [window])
    }

    @Test func doesNotAppearOncePurchased() async {
        await displayPrompt(purchaseState: .purchased, in: StubWindow(isVisible: true))
        #expect(paywallPresenter.windows.isEmpty)
    }

    @Test func doesNotReopenAClosedWindow() async {
        await displayPrompt(purchaseState: .readyForPurchase(products: []), in: StubWindow(isVisible: false))
        #expect(paywallPresenter.windows.isEmpty)
    }

    private func displayPrompt(purchaseState: PurchaseState, in window: StubWindow) async {
        Container.shared.purchaseRepository.register { SpyRepository(noOnions: purchaseState) }
        await AppRatingsPrompter { _ in Issue.record("Requested a review instead of showing the paywall") }
            .displayRatingsPrompt(in: window)
    }
}
#endif
