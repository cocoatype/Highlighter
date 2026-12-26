//  Created by Geoff Pado on 6/30/25.
//  Copyright © 2025 Cocoatype, LLC. All rights reserved.

import Testing

import FactoryKit
import FactoryTesting

import LoggingDoubles
import Purchasing
import PurchasingDoubles

@testable import Logging
@testable import Paywall

@MainActor @Suite(.container)
struct PurchaserTests {
    @available(iOS 18.0, macOS 15.0, *)
    @Test("Making purchase sends purchase started log")
    func purchaseStartedLog() async throws {
        let logger = SpyLogger()
        Container.shared.logger.register { logger }
        Container.shared.purchaseRepository.register { SpyRepository() }
        _ = try await Purchaser()
            .purchase(
                PaywallOption(
                    product: StubProduct(
                        duration: .monthly
                    ),
                    isTrialEligible: false
                )
            )

        #expect(logger.loggedEvents.count == 1)
        let event = try #require(logger.loggedEvents.first)
        #expect(event.value == "Paywall.purchaseStarted")
    }

    @available(iOS 18.0, macOS 15.0, *)
    @Test("Failed purchase still sends purchase started log")
    func failedPurchaseStartedLog() async throws {
        let logger = SpyLogger()
        Container.shared.logger.register { logger }
        Container.shared.purchaseRepository.register { SpyRepository(purchaseError: PurchaserTestError.failed) }
        await #expect(throws: PurchaserTestError.failed) {
            try await Purchaser()
                .purchase(
                    PaywallOption(
                        product: StubProduct(
                            duration: .monthly
                        ),
                        isTrialEligible: false
                    )
                )
        }

        #expect(logger.loggedEvents.count == 1)
        let event = try #require(logger.loggedEvents.first)
        #expect(event.value == "Paywall.purchaseStarted")
    }
}

private enum PurchaserTestError: Error {
    case failed
}
