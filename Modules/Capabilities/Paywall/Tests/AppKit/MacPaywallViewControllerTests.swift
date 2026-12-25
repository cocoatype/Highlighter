//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit
import Testing

import FactoryKit
import FactoryTesting

import LoggingDoubles
import Purchasing
import PurchasingDoubles

@testable import Paywall

@MainActor @Suite(.container)
struct MacPaywallViewControllerTests {
    private struct TestError: Error {}

    /// Like `StoreRepository`, can't get the products or the purchase state until it's online.
    private final class OfflineRepository: PurchaseRepository, @unchecked Sendable {
        var isOnline = false

        var withCheese: PurchaseState { .loading }
        var noOnions: PurchaseState { isOnline ? .readyForPurchase(products: []) : .loading }

        var products: [any PurchaseProduct] {
            get throws {
                guard isOnline else { throw TestError() }
                return [StubProduct(duration: .annual)]
            }
        }

        func start() {}
        func purchase(_ product: any PurchaseProduct) async throws -> PurchaseState { .loading }
        func restore() async -> PurchaseState { .loading }
    }

    init() {
        Container.shared.logger.register { StubLogger() }
    }

    @available(macOS 15.0, *)
    @Test func appearanceLoggedOnceOnAppear() {
        let logger = SpyLogger()
        Container.shared.logger.register { logger }
        register(SpyRepository())

        let viewController = MacPaywallViewController(isModal: true)
        _ = viewController.view
        viewController.viewDidAppear()
        viewController.viewDidAppear()

        #expect(logger.loggedEvents.map(\.name) == [.purchaseMarketingDisplayed])
    }

    // MARK: Loading

    @Test func showsOptionsWhenLoaded() async {
        register(readyRepository())
        let footer = await loadedPaywall().footerView

        #expect(footer.contentStack.isHidden == false)
        #expect(footer.errorStack.isHidden)
        #expect(footer.loadingIndicator.isHidden)
        #expect((0..<footer.durationPicker.segmentCount).map { footer.durationPicker.label(forSegment: $0) } == [
            Strings.PaywallOption.Monthly.shortName,
            Strings.PaywallOption.Yearly.shortName,
        ])
        #expect(footer.durationPicker.selectedSegment == 1)
        #expect(footer.purchaseButton.isEnabled)
    }

    @Test func showsRetryWhenLoadingFails() async {
        register(SpyRepository(productsError: TestError()))
        let footer = await loadedPaywall().footerView

        #expect(footer.errorStack.isHidden == false)
        #expect(footer.contentStack.isHidden)
        #expect(footer.loadingIndicator.isHidden)
    }

    @Test func retryingAfterAFailedLoadAllowsPurchasing() async {
        let repository = OfflineRepository()
        Container.shared.purchaseRepository.register { repository }
        let paywall = await loadedPaywall()
        #expect(paywall.footerView.purchaseButton.isEnabled == false)

        repository.isOnline = true
        paywall.footerView.retryButton.performClick(nil)
        await paywall.loadTask?.value

        #expect(paywall.footerView.contentStack.isHidden == false)
        #expect(paywall.footerView.purchaseButton.isEnabled)
    }

    @Test func choosingADurationSelectsItsOption() async {
        register(readyRepository())
        let paywall = await loadedPaywall()
        let picker = paywall.footerView.durationPicker

        picker.selectedSegment = 0
        picker.sendAction(picker.action, to: picker.target)

        #expect(paywall.viewModel.selectedOption?.duration == .monthly)
    }

    // MARK: Purchasing

    @Test func purchaseButtonPurchases() async {
        register(readyRepository(purchaseResponse: .purchased))
        let paywall = await loadedPaywall()

        await confirmation { completed in
            paywall.purchaseCompletionHandler = { completed() }
            paywall.footerView.purchaseButton.performClick(nil)
            await paywall.storeTask?.value
        }

        #expect(paywall.footerView.purchaseButton.title == Strings.PurchaseButton.purchasedTitle)
        #expect(paywall.footerView.purchaseButton.isEnabled == false)
    }

    @Test func failedPurchaseShowsAlertAndCanBeRetried() async {
        register(readyRepository(purchaseError: TestError()))
        let paywall = await loadedPaywall()
        var alerts = [NSAlert]()
        paywall.showAlert = { alert, _ in alerts.append(alert) }

        paywall.footerView.purchaseButton.performClick(nil)
        await paywall.storeTask?.value

        #expect(alerts.map(\.messageText) == [Strings.PurchaseErrorAlertModifier.errorTitle])
        #expect(alerts.map(\.informativeText) == [Strings.PurchaseErrorAlertModifier.errorMessage])
        #expect(paywall.footerView.purchaseButton.isEnabled)
        #expect(paywall.storeTask == nil)
    }

    // MARK: Restoring

    @Test func restoreLinkRestores() async throws {
        register(readyRepository())

        try await confirmation { restored in
            let paywall = await loadedPaywall(restore: { restored() })
            try #require(paywall.footerView.linkButtons.first).performClick(nil)
            await paywall.storeTask?.value
        }
    }

    @Test func failedRestoreShowsAlert() async throws {
        register(readyRepository())
        let paywall = await loadedPaywall(restore: { throw TestError() })
        var alerts = [NSAlert]()
        paywall.showAlert = { alert, _ in alerts.append(alert) }

        try #require(paywall.footerView.linkButtons.first).performClick(nil)
        await paywall.storeTask?.value

        #expect(alerts.map(\.messageText) == [Strings.RestoreErrorAlert.errorTitle])
    }

    // MARK: Keyboard and Layout

    @Test func returnPurchasesAndEscapeCloses() async {
        register(readyRepository())
        let paywall = await loadedPaywall()

        #expect(paywall.footerView.purchaseButton.keyEquivalent == "\r")
        #expect(paywall.closeButton.keyEquivalent == "\u{1b}")
    }

    @Test(arguments: [true, false])
    func closeButtonIsOnlyShownWhenModal(isModal: Bool) {
        register(SpyRepository())
        let paywall = MacPaywallViewController(isModal: isModal)
        _ = paywall.view

        #expect(paywall.closeButton.isHidden == !isModal)
    }

    @Test func sheetIsSizedLikeCatalyst() {
        register(SpyRepository())
        let sheet = SheetPaywallPresenter().makeSheet()

        #expect(sheet.contentViewController is MacPaywallViewController)
        #expect(sheet.contentView?.frame.size == NSSize(width: 640, height: 640))
    }

    // MARK: Helpers

    private func register(_ repository: SpyRepository) {
        Container.shared.purchaseRepository.register { repository }
    }

    private func readyRepository(
        purchaseResponse: PurchaseState = .loading,
        purchaseError: (any Error)? = nil
    ) -> SpyRepository {
        SpyRepository(
            withCheese: .readyForPurchase(products: []),
            noOnions: .readyForPurchase(products: []),
            products: [StubProduct(price: 0.99, duration: .monthly), StubProduct(price: 4.99, duration: .annual)],
            purchaseResponse: purchaseResponse,
            purchaseError: purchaseError
        )
    }

    private func loadedPaywall(restore: @escaping PaywallViewModel.RestoreAction = {}) async -> MacPaywallViewController {
        let viewModel = PaywallViewModel(restore: restore)
        let paywall = MacPaywallViewController(isModal: true, viewModel: viewModel)
        _ = paywall.view
        await viewModel.load()
        return paywall
    }
}
#endif
