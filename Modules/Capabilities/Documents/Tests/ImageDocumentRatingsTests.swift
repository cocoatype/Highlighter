//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import AppKit
import Testing
import UniformTypeIdentifiers

import FactoryKit
import FactoryTesting

import Defaults
import DefaultsDoubles
import LoggingDoubles
import Paywall
import PaywallDoubles
import Purchasing
import PurchasingDoubles

@testable import Documents

/// These save for the tenth time, when the paywall appears. Reviews are requested from the real App Store, so every
/// milestone for one is already recorded as prompted, whatever the number of saves is.
@MainActor @Suite(.container)
struct ImageDocumentRatingsTests {
    private let defaults = StubDefaultsProvider(numberOfSaves: 9)
    private let paywallPresenter = SpyPaywallPresenter()
    private let url = FileManager.default.temporaryDirectory.appendingPathComponent("\(UUID().uuidString).png")
    private let window = StubVisibleWindow()

    init() {
        defaults.set(.max, for: Keys.lastRatingMilestone)
        Container.shared.defaults.register { [defaults] in defaults }
        Container.shared.logger.register { StubLogger() }
        Container.shared.paywallPresenter.register { [paywallPresenter] in paywallPresenter }
        Container.shared.purchaseRepository.register { SpyRepository(noOnions: .readyForPurchase(products: [])) }
    }

    @Test(arguments: [NSDocument.SaveOperationType.saveOperation, .saveAsOperation])
    func savingPromptsInTheSavedWindow(operation: NSDocument.SaveOperationType) async throws {
        defer { try? FileManager.default.removeItem(at: url) }
        let document = try makeDocument()

        try await document.save(to: url, ofType: UTType.png.identifier, for: operation)
        await document.ratingsPromptTask?.value

        #expect(defaults.value(for: Keys.numberOfSaves) == 10)
        #expect(paywallPresenter.windows == [window])
        #expect(document.ratingsPromptTask == nil)
    }

    @Test func failedSavesDoNotPrompt() async throws {
        let document = try makeDocument()

        await #expect(throws: (any Error).self) {
            try await document.save(
                to: url.appendingPathComponent("missing.png"),
                ofType: UTType.png.identifier,
                for: .saveAsOperation
            )
        }

        #expect(document.ratingsPromptTask == nil)
        #expect(paywallPresenter.windows.isEmpty)
    }

    @Test func closingAfterSavingCancelsThePrompt() async throws {
        let document = try makeDocument()

        document.didExportImage()
        let task = try #require(document.ratingsPromptTask)
        document.close()
        #expect(task.isCancelled)
        await task.value

        #expect(paywallPresenter.windows.isEmpty)
    }

    private func makeDocument() throws -> ImageDocument {
        let document = ImageDocument()
        try document.read(from: ImageDocumentTests.pngData(width: 8, height: 8), ofType: UTType.png.identifier)
        document.addWindowController(NSWindowController(window: window))
        return document
    }
}
#endif
