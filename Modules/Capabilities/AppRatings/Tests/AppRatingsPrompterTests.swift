//  Created by Geoff Pado on 7/29/22.
//  Copyright © 2022 Cocoatype, LLC. All rights reserved.

import Testing
import UIKit

import FactoryKit
import FactoryTesting

import Defaults
import DefaultsDoubles
import Editing
import LoggingDoubles
import TestHelpers

@testable import AppRatings
@testable import Logging

@MainActor @Suite(.container)
struct AppRatingsPrompterTests {
    init() {
        Container.shared.ratingRequestDelay.register { 0 }
    }

    @Test(arguments: [
        (1, false),
        (3, true),
        (5, false),
        (6, true),
    ]) @available(iOS 18.0, *)
    func displayRatingsPrompt(numberOfSaves: Int, shouldDisplay: Bool) async throws {
        Container.shared.defaults.register { @MainActor in
            StubDefaultsProvider(numberOfSaves: numberOfSaves)
        }
        Container.shared.logger.register { SpyLogger() }
        let expectedCount = shouldDisplay ? 1 : 0
        try await confirmation(expectedCount: expectedCount) { confirmation in
            let prompter = AppRatingsPrompter { _ in
                confirmation.confirm()
            }

            let windowScene = try InstanceHelper.create(UIWindowScene.self)
            await prompter.displayRatingsPrompt(in: windowScene)
        }
    }

    @Test @available(iOS 18.0, *)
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

    @Test @available(iOS 18.0, *)
    func displayingPromptLogsEvent() async throws {
        let spy = SpyLogger()
        Container.shared.logger.register { spy }
        Container.shared.defaults.register { @MainActor in
            StubDefaultsProvider(numberOfSaves: 999)
        }
        let prompter = AppRatingsPrompter { _ in }
        let windowScene = try InstanceHelper.create(UIWindowScene.self)

        await prompter.displayRatingsPrompt(in: windowScene)

        let event = try #require(spy.loggedEvents.first)
        #expect(event.value == "AppRatingsPrompter.requestedRating")
    }

    @Test @available(iOS 18.0, *)
    func promptWaitsForDelay() async throws {
        Container.shared.ratingRequestDelay.register { 0.1 }
        Container.shared.logger.register { SpyLogger() }
        Container.shared.defaults.register { @MainActor in
            StubDefaultsProvider(numberOfSaves: 3)
        }
        let start = ContinuousClock.now
        var requestTime: ContinuousClock.Instant?
        let prompter = AppRatingsPrompter { _ in requestTime = .now }

        await prompter.displayRatingsPrompt(in: try InstanceHelper.create(UIWindowScene.self))

        #expect(try #require(requestTime) - start >= .milliseconds(100))
    }
}
