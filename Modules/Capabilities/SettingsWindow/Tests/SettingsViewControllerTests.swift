//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit
import Testing

import FactoryKit
import FactoryTesting

import DefaultsDoubles
import LoggingDoubles
import Paywall
import Purchasing
import PurchasingDoubles

@testable import SettingsWindow

@MainActor @Suite(.container)
struct SettingsViewControllerTests {
    init() {
        Container.shared.defaults.register { @MainActor in StubDefaultsProvider() }
        Container.shared.logger.register { StubLogger() }
    }

    @Test(arguments: [
        PurchaseState.loading,
        .readyForPurchase(products: []),
        .purchasing,
        .restoring,
        .unavailable,
    ])
    func showsThePaywallUntilPurchased(purchaseState: PurchaseState) {
        let viewController = makeViewController(SpyRepository(withCheese: purchaseState))
        #expect(viewController.children.count == 1)
        #expect(viewController.children.first is MacPaywallViewController)
    }

    @Test func showsTheWordListOncePurchased() {
        let viewController = makeViewController(SpyRepository(withCheese: .purchased))
        #expect(viewController.children.count == 1)
        #expect(viewController.children.first is WordListViewController)
    }

    @Test func completingAPurchaseSwitchesToTheWordList() async throws {
        let viewController = makeViewController(SpyRepository(withCheese: .loading, noOnions: .purchased))
        let paywall = try #require(viewController.children.first as? MacPaywallViewController)

        paywall.purchaseCompletionHandler?()
        await viewController.refreshTask?.value

        #expect(viewController.children.count == 1)
        #expect(viewController.children.first is WordListViewController)
        #expect(viewController.view.subviews == viewController.children.map(\.view))
        #expect(viewController.children.first?.view.frame == viewController.view.bounds)
    }

    @Test func refreshingKeepsThePaywallThatIsShowing() async {
        let viewController = makeViewController(SpyRepository(noOnions: .readyForPurchase(products: [])))
        let paywall = viewController.children.first

        viewController.refreshPurchaseState()
        await viewController.refreshTask?.value

        #expect(viewController.children.first === paywall)
    }

    @Test func activatingTheWindowPicksUpAPurchaseMadeElsewhere() async throws {
        register(SpyRepository(withCheese: .loading, noOnions: .purchased))
        let windowController = SettingsWindowController()
        let viewController = try #require(windowController.contentViewController as? SettingsViewController)

        NotificationCenter.default.post(name: NSWindow.didBecomeKeyNotification, object: windowController.window)
        await viewController.refreshTask?.value

        #expect(viewController.children.first is WordListViewController)
    }

    // MARK: Helpers

    private func register(_ repository: SpyRepository) {
        Container.shared.purchaseRepository.register { repository }
    }

    private func makeViewController(_ repository: SpyRepository) -> SettingsViewController {
        register(repository)
        let viewController = SettingsViewController()
        _ = viewController.view
        return viewController
    }
}
#endif
