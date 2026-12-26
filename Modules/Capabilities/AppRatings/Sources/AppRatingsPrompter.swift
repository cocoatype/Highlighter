//  Created by Geoff Pado on 5/25/19.
//  Copyright © 2019 Cocoatype, LLC. All rights reserved.

import Foundation
import StoreKit

import FactoryKit

import Defaults
import ErrorHandling
import Logging
import Paywall
import Purchasing

public struct AppRatingsPrompter {
    #if os(macOS)
    public init() {
        // `AppStore.requestReview(in:)` replaces this, but needs a view controller, which a window might not have.
        self.init(ratingRequestMethod: { _ in SKStoreReviewController.requestReview() })
    }

    typealias RatingRequestMethod = @MainActor (NSWindow) -> Void
    #else
    public init() {
        self.init(
            ratingRequestMethod: SKStoreReviewController.requestReview(in:)
        )
    }

    typealias RatingRequestMethod = @MainActor (UIWindowScene) -> Void
    #endif

    init(ratingRequestMethod: @escaping RatingRequestMethod) {
        self.ratingRequestMethod = ratingRequestMethod
    }

    #if os(macOS)
    /// Call this after `Keys.numberOfSaves` has been updated for a save or export.
    ///
    /// - Parameter window: the window that was saved, where the paywall appears.
    @MainActor
    public func displayRatingsPrompt(in window: NSWindow?) async {
        guard let window else { return logMissingWindow() }

        await displayPrompt {
            // the window may have been saved because it was closing
            guard window.isVisible else { return }
            paywallPresenter.presentPaywall(in: window)
        } requestRating: {
            ratingRequestMethod(window)
        }
    }
    #else
    @MainActor
    public func displayRatingsPrompt(in windowScene: UIWindowScene?) async {
        guard let windowScene else { return logMissingWindow() }

        await displayPrompt {
            guard #available(iOS 16.0, *) else { return }
            windowScene.windows.first?.rootViewController?.present(PaywallHostingController(), animated: true)
        } requestRating: {
            ratingRequestMethod(windowScene)
        }
    }
    #endif

    @MainActor
    private func displayPrompt(presentPaywall: () -> Void, requestRating: () -> Void) async {
        let numberOfSaves = defaults.value(for: Keys.numberOfSaves)

        // the paywall goes first because it only appears at this exact number, while a review can wait for the next save
        if numberOfSaves == Self.paywallNumberOfSaves, #available(iOS 16.0, *) {
            guard await repository.noOnions != .purchased else { return }

            presentPaywall()
        } else if let milestone = unpromptedMilestone(forNumberOfSaves: numberOfSaves) {
            // recorded before waiting, so another save during the delay doesn't request a second review
            defaults.set(milestone, for: Keys.lastRatingMilestone)
            if let appVersion { defaults.set(appVersion, for: Keys.lastRatingVersion) }

            do {
                try await Task.sleep(nanoseconds: UInt64(ratingRequestDelay * 1_000_000_000))
            } catch { return }

            requestRating()
            logger.log(Event(name: .requestedRating, info: [:]))
        }
    }

    private func logMissingWindow() {
        errorHandler.log(AppRatingsError.missingWindowScene,
                         module: "AppRatings",
                         type: "AppRatingsPrompter")
    }

    /// The latest milestone, if it hasn't been prompted for yet and this version of the app hasn't prompted.
    @MainActor
    private func unpromptedMilestone(forNumberOfSaves numberOfSaves: Int) -> Int? {
        guard let milestone = RatingMilestone.latest(forNumberOfSaves: numberOfSaves),
              milestone > defaults.value(for: Keys.lastRatingMilestone),
              appVersion == nil || appVersion != defaults.value(for: Keys.lastRatingVersion)
        else { return nil }

        return milestone
    }

    // MARK: Boilerplate

    private static let paywallNumberOfSaves = 10
    @Injected(\.appVersion) private var appVersion
    @Injected(\.defaults) private var defaults
    @Injected(\.errorHandler) private var errorHandler
    @Injected(\.logger) private var logger
    #if os(macOS)
    @Injected(\.paywallPresenter) private var paywallPresenter
    #endif
    @Injected(\.ratingRequestDelay) private var ratingRequestDelay
    private let ratingRequestMethod: RatingRequestMethod
    @Injected(\.purchaseRepository) private var repository
}

private enum AppRatingsError: Error {
    case missingWindowScene
}

extension Event.Name {
    static let requestedRating = Event.Name("AppRatingsPrompter.requestedRating")
}
