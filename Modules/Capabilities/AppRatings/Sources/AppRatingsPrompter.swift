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
    public init() {
        self.init(
            ratingRequestMethod: SKStoreReviewController.requestReview(in:)
        )
    }

    typealias RatingRequestMethod = @MainActor (UIWindowScene) -> Void
    init(
        ratingRequestMethod: @escaping RatingRequestMethod = SKStoreReviewController.requestReview(in:)
    ) {
        self.ratingRequestMethod = ratingRequestMethod
    }

    @MainActor
    public func displayRatingsPrompt(in windowScene: UIWindowScene?) async {
        guard let windowScene else {
            errorHandler.log(AppRatingsError.missingWindowScene,
                             module: "AppRatings",
                             type: "AppRatingsPrompter")
            return
        }

        let numberOfSaves = defaults.value(for: Keys.numberOfSaves)

        // the paywall goes first because it only appears at this exact number, while a review can wait for the next save
        if numberOfSaves == Self.paywallNumberOfSaves, #available(iOS 16.0, *) {
            guard let topViewController = windowScene.windows.first?.rootViewController,
                  await repository.noOnions != .purchased
            else { return }

            topViewController.present(PaywallHostingController(), animated: true)
        } else if let milestone = unpromptedMilestone(forNumberOfSaves: numberOfSaves) {
            // recorded before waiting, so another save during the delay doesn't request a second review
            defaults.set(milestone, for: Keys.lastRatingMilestone)
            if let appVersion { defaults.set(appVersion, for: Keys.lastRatingVersion) }

            do {
                try await Task.sleep(nanoseconds: UInt64(ratingRequestDelay * 1_000_000_000))
            } catch { return }

            ratingRequestMethod(windowScene)
            logger.log(Event(name: .requestedRating, info: [:]))
        }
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
