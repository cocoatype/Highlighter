//  Created by Geoff Pado on 7/16/25.
//  Copyright © 2025 Cocoatype, LLC. All rights reserved.

import AppIntents
import Testing

import FactoryKit

import AppNavigation
import AppNavigationDoubles
import DesignSystem
import LoggingDoubles
import PurchasingDoubles
import Redactions

@testable import Logging
@testable import Shortcuts

@Suite(.container)
struct OpenImageIntentTests {
    @available(iOS 17, *)
    @Test func throwsErrorIfUnpurchased() async throws {
        Container.shared.purchaseRepository.register {
            SpyRepository(noOnions: .unavailable)
        }

        let error = try await #require(throws: ShortcutsRedactorError.self) {
            try await OpenImageIntent().perform()
        }

        #expect(error.isUnpurchased == true)
    }

    #if targetEnvironment(macCatalyst) || os(macOS)
    @available(iOS 17, *)
    @Test func throwsErrorIfMissingURL() async throws {
        Container.shared.purchaseRepository.register {
            SpyRepository(noOnions: .purchased)
        }

        let file = IntentFile(data: Data(), filename: "sample")

        let error = try await #require(throws: ShortcutsRedactorError.self) {
            try await OpenImageIntent(sourceImage: file, redactions: [])
                .perform()
        }

        #expect(error.isNoURL == true)
    }
    #else
    @available(iOS 17, *)
    @Test func throwsErrorIfMissingImage() async throws {
        Container.shared.purchaseRepository.register {
            SpyRepository(noOnions: .purchased)
        }

        let file = IntentFile(data: Data(), filename: "sample")

        let error = try await #require(throws: ShortcutsRedactorError.self) {
            try await OpenImageIntent(sourceImage: file, redactions: [])
                .perform()
        }

        #expect(error.isNoImage == true)
    }
    #endif

    @available(iOS 18, macOS 15.0, *) @MainActor
    @Test func opensImage() async throws {
        let navigator = SpyNavigator()

        Container.shared.purchaseRepository.register {
            SpyRepository(noOnions: .purchased)
        }

        #if targetEnvironment(macCatalyst) || os(macOS)
        let file = IntentFile(fileURL: URL(fileURLWithPath: "/path/to/image.png"))
        #else
        let sampleImageData = try SampleImage.data()
        let file = IntentFile(data: sampleImageData, filename: "sample")
        #endif

        _ = try await OpenImageIntent(
            sourceImage: file,
            redactions: [],
            navigator: navigator
        ).perform()

        #expect(navigator.route?.isEditor == true)
    }

    #if !targetEnvironment(macCatalyst) && !os(macOS)
    @available(iOS 18, macOS 15.0, *) @MainActor
    @Test func passesImageDataAndRedactionsToEditor() async throws {
        let navigator = SpyNavigator()
        Container.shared.purchaseRepository.register {
            SpyRepository(noOnions: .purchased)
        }

        let imageData = try SampleImage.data()
        let redaction = Redaction(rgb: RGB(hex: 0x000000), parts: [])

        _ = try await OpenImageIntent(
            sourceImage: IntentFile(data: imageData, filename: "sample"),
            redactions: [redaction],
            navigator: navigator
        ).perform()

        guard case .editor(let routeData, let routeRedactions) = navigator.route else {
            Issue.record("Expected an editor route, got \(String(describing: navigator.route))")
            return
        }
        #expect(routeData == imageData)
        #expect(routeRedactions == [redaction])
    }
    #endif

    @available(iOS 18, macOS 15.0, *) @MainActor
    @Test func logsUsageEvent() async throws {
        let logger = SpyLogger()
        Container.shared.logger.register { logger }
        Container.shared.purchaseRepository.register {
            SpyRepository(noOnions: .purchased)
        }

        #if targetEnvironment(macCatalyst) || os(macOS)
        let file = IntentFile(fileURL: URL(fileURLWithPath: "/path/to/image.png"))
        #else
        let sampleImageData = try SampleImage.data()
        let file = IntentFile(data: sampleImageData, filename: "sample")
        #endif

        _ = try await OpenImageIntent(
            sourceImage: file,
            redactions: [],
            navigator: SpyNavigator()
        ).perform()

        let event = try #require(logger.loggedEvents.first { loggedEvent in
            loggedEvent.name == "Shortcuts.intentUsed"
        })
        #expect(event.info["usage"] == "openImage")
    }
}
