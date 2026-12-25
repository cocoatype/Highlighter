//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit
import Testing

import FactoryKit
import FactoryTesting

import Defaults
import DefaultsDoubles
import Logging
import LoggingDoubles
import Paywall
import PaywallDoubles

@testable import Unpurchased

@MainActor @Suite(.container)
struct SheetUnpurchasedAlertPresenterTests {
    private let defaults = StubDefaultsProvider()
    private let paywallPresenter = SpyPaywallPresenter()
    private let window = SpySheetWindow()

    init() {
        let defaults = defaults
        let paywallPresenter = paywallPresenter
        Container.shared.defaults.register { defaults }
        Container.shared.logger.register { StubLogger() }
        Container.shared.paywallPresenter.register { paywallPresenter }
    }

    @Test func presentsTheAlertWithARouteToThePaywall() {
        SheetUnpurchasedAlertPresenter().presentAlert(for: .autoRedactions(), in: window)
        #expect(window.begunSheet != nil)

        window.respondToSheet(with: .alertFirstButtonReturn)
        #expect(paywallPresenter.windows == [window])
    }

    @available(macOS 15.0, *)
    @Test func logsThePresentation() {
        let logger = SpyLogger()
        Container.shared.logger.register { logger }

        SheetUnpurchasedAlertPresenter().presentAlert(for: .autoRedactions(), in: window)

        #expect(logger.loggedEvents.map(\.name) == ["UnpurchasedAlertController.viewDidAppear"])
    }

    @Test func showsMessageAndButtons() {
        let feature = UnpurchasedFeature.autoRedactions()
        let nsAlert = alert(for: feature).nsAlert

        #expect(nsAlert.messageText == Strings.UnpurchasedAlert.title)
        #expect(nsAlert.informativeText == feature.message)
        #expect(nsAlert.buttons.map(\.title) == [
            Strings.UnpurchasedAlert.learnMoreButton,
            Strings.UnpurchasedAlert.hideButton,
            Strings.UnpurchasedAlert.dismissButton,
        ])
    }

    @Test func returnLearnsMoreAndEscapeDismisses() {
        let buttons = alert(for: .autoRedactions()).nsAlert.buttons

        #expect(buttons.first?.keyEquivalent == "\r")
        #expect(buttons.last?.keyEquivalent == "\u{1b}")
    }

    @Test func learnMoreShowsThePaywallInTheSameWindow() {
        alert(for: .autoRedactions()).respond(to: .alertFirstButtonReturn)

        #expect(paywallPresenter.windows == [window])
        #expect(defaults.value(for: Keys.hideAutoRedactions) == false)
    }

    @Test func learnMoreUsesTheFeaturesOwnAction() async {
        await confirmation { learnedMore in
            alert(for: .autoRedactions { learnedMore() }).respond(to: .alertFirstButtonReturn)
        }

        #expect(paywallPresenter.windows.isEmpty)
    }

    @Test func hideHidesTheFeature() {
        alert(for: .autoRedactions()).respond(to: .alertSecondButtonReturn)

        #expect(defaults.value(for: Keys.hideAutoRedactions))
        #expect(paywallPresenter.windows.isEmpty)
    }

    @Test(arguments: [
        (Keys.hideAutoRedactions as Key<Bool>?, NSApplication.ModalResponse.alertThirdButtonReturn),
        (nil, .alertSecondButtonReturn),
    ])
    func dismissDoesNothing(hideFeatureKey: Key<Bool>?, response: NSApplication.ModalResponse) {
        let feature = UnpurchasedFeature(message: "", learnMoreAction: nil, hideFeatureKey: hideFeatureKey)
        alert(for: feature).respond(to: response)

        #expect(defaults.value(for: Keys.hideAutoRedactions) == false)
        #expect(paywallPresenter.windows.isEmpty)
    }

    private func alert(for feature: UnpurchasedFeature) -> UnpurchasedAlert {
        SheetUnpurchasedAlertPresenter().alert(for: feature, in: window)
    }
}
#endif
