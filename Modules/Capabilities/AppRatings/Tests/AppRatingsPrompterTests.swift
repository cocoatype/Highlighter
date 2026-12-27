//  Created by Geoff Pado on 7/29/22.
//  Copyright © 2022 Cocoatype, LLC. All rights reserved.

import Testing

#if os(macOS)
import AppKit
#else
import UIKit
#endif

import FactoryKit
import FactoryTesting

import Defaults
import DefaultsDoubles
import LoggingDoubles
import Purchasing
import PurchasingDoubles
import TestHelpers

#if os(macOS)
import Paywall
import PaywallDoubles
#endif

@testable import AppRatings
@testable import Logging

@MainActor @Suite(.container)
struct AppRatingsPrompterTests {
    init() {
        Container.shared.appVersion.register { "2.0" }
        Container.shared.purchaseRepository.register { SpyRepository() }
        Container.shared.ratingRequestDelay.register { 0 }
        #if os(macOS)
        let paywallPresenter = SpyPaywallPresenter()
        Container.shared.paywallPresenter.register { paywallPresenter }
        #endif
    }

    @Test(arguments: [
        // number of saves, last milestone, last version, whether to prompt
        (2, 0, String?.none, false),
        (3, 0, nil, true),
        (4, 3, "1.0", false),
        // a milestone reached in a version that already prompted waits for the next version
        (12, 3, "2.0", false),
        (13, 3, "1.0", true),
        // people already past several milestones are asked once
        (100, 0, nil, true),
        (101, 90, "1.0", false),
        (120, 90, "1.0", true),
        // the paywall appears instead
        (10, 0, nil, false),
    ]) @available(iOS 18.0, macOS 15.0, *)
    func displayRatingsPrompt(
        numberOfSaves: Int,
        lastMilestone: Int,
        lastVersion: String?,
        shouldDisplay: Bool
    ) async throws {
        let defaults = StubDefaultsProvider(numberOfSaves: numberOfSaves)
        defaults.set(lastMilestone, for: Keys.lastRatingMilestone)
        if let lastVersion { defaults.set(lastVersion, for: Keys.lastRatingVersion) }
        Container.shared.defaults.register { @MainActor in defaults }
        Container.shared.logger.register { SpyLogger() }
        let expectedCount = shouldDisplay ? 1 : 0
        try await confirmation(expectedCount: expectedCount) { confirmation in
            let prompter = AppRatingsPrompter { _ in
                confirmation.confirm()
            }

            let location = try promptLocation()
            await prompter.displayRatingsPrompt(in: location)
        }
    }

    @Test @available(iOS 18.0, macOS 15.0, *)
    func displayingPromptSavesMilestoneAndVersion() async throws {
        let defaults = StubDefaultsProvider(numberOfSaves: 14)
        Container.shared.defaults.register { @MainActor in defaults }
        Container.shared.logger.register { SpyLogger() }
        let prompter = AppRatingsPrompter { _ in }

        await prompter.displayRatingsPrompt(in: try promptLocation())

        #expect(defaults.value(for: Keys.lastRatingMilestone) == 12)
        #expect(defaults.value(for: Keys.lastRatingVersion) == "2.0")
    }

    @Test @available(iOS 18.0, macOS 15.0, *)
    func displayingPromptWithNoWindowSceneLogsError() async throws {
        Container.shared.defaults.register { @MainActor in
            StubDefaultsProvider(numberOfSaves: 1)
        }
        let spy = SpyLogger()
        Container.shared.logger.register { spy }
        let prompter = AppRatingsPrompter { _ in }

        await prompter.displayRatingsPrompt(in: nil)

        let event = try #require(spy.loggedEvents.first)
        #expect(event.value == "TelemetryDeck.Error.occurred")
        #expect(event.info["TelemetryDeck.Error.id"] == "AppRatingsError.missingWindowScene")
    }

    @Test @available(iOS 18.0, macOS 15.0, *)
    func displayingPromptLogsEvent() async throws {
        let spy = SpyLogger()
        Container.shared.logger.register { spy }
        Container.shared.defaults.register { @MainActor in
            StubDefaultsProvider(numberOfSaves: 999)
        }
        let prompter = AppRatingsPrompter { _ in }
        let location = try promptLocation()

        await prompter.displayRatingsPrompt(in: location)

        let event = try #require(spy.loggedEvents.first)
        #expect(event.value == "AppRatingsPrompter.requestedRating")
    }

    @Test @available(iOS 18.0, macOS 15.0, *)
    func promptWaitsForDelay() async throws {
        Container.shared.ratingRequestDelay.register { 0.1 }
        Container.shared.logger.register { SpyLogger() }
        Container.shared.defaults.register { @MainActor in
            StubDefaultsProvider(numberOfSaves: 3)
        }
        let start = ContinuousClock.now
        var requestTime: ContinuousClock.Instant?
        let prompter = AppRatingsPrompter { _ in requestTime = .now }

        await prompter.displayRatingsPrompt(in: try promptLocation())

        #expect(try #require(requestTime) - start >= .milliseconds(100))
    }

    @Test @available(iOS 18.0, macOS 15.0, *)
    func savingAgainDuringDelayDoesNotPromptTwice() async throws {
        Container.shared.ratingRequestDelay.register { 0.1 }
        Container.shared.logger.register { SpyLogger() }
        let defaults = StubDefaultsProvider(numberOfSaves: 3)
        Container.shared.defaults.register { @MainActor in defaults }
        let location = try promptLocation()

        await confirmation(expectedCount: 1) { confirmation in
            let prompter = AppRatingsPrompter { _ in confirmation.confirm() }

            let firstPrompt = Task { await prompter.displayRatingsPrompt(in: location) }
            let secondPrompt = Task { await prompter.displayRatingsPrompt(in: location) }
            await firstPrompt.value
            await secondPrompt.value
        }
    }

    #if os(macOS)
    private func promptLocation() throws -> NSWindow { StubWindow(isVisible: true) }
    #else
    private func promptLocation() throws -> UIWindowScene { try InstanceHelper.create(UIWindowScene.self) }
    #endif
}
