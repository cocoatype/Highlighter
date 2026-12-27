//  Created by Geoff Pado on 12/5/24.
//  Copyright © 2024 Cocoatype, LLC. All rights reserved.

import Foundation
import Testing

import FactoryKit
import FactoryTesting

import Defaults
import DefaultsDoubles
import LoggingDoubles

@testable import Exporting
@testable import Logging

@Suite(.container)
struct InPlaceExporterTests {
    @available(iOS 18.0, macOS 15.0, *)
    @Test("When export succeeds, an event is logged")
    func exportSucceeds() async throws {
        Container.shared.defaults.register { @MainActor in
            StubDefaultsProvider()
        }
        let logger = SpyLogger()
        Container.shared.logger.register { logger }
        let exporter = InPlaceExporter(
            asset: StubExportableAsset(),
            outputFactory: StubOutputFactory(),
            library: StubPhotoLibrary()
        )

        try await exporter.export()

        let loggedEvent = try #require(logger.loggedEvents.first)
        #expect(loggedEvent.name == "Exporting.successfulExport")
        #expect(loggedEvent.info["style"] == "inPlace")
        #expect(loggedEvent.info["exportCount"] == "1")

        let milestoneEvent = try #require(logger.loggedEvents.last)
        #expect(milestoneEvent.name == "Activation.milestoneReached")
        #expect(milestoneEvent.info == ["milestone": "firstExport", "style": "inPlace"])
    }
}
