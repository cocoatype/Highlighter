//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Testing

import FactoryKit
import FactoryTesting

import Defaults
import DefaultsDoubles
import LoggingDoubles

@testable import Logging

@MainActor @Suite(.container)
struct ActivationRecorderTests {
    init() {
        let defaults = StubDefaultsProvider()
        Container.shared.defaults.register { @MainActor in defaults }
    }

    @Test(arguments: [
        (
            ActivationMilestone.firstEditorOpen(reason: .photoPicker),
            ["milestone": "firstEditorOpen", "reason": "photoPicker"]
        ),
        (.firstStroke(tool: "lasso"), ["milestone": "firstStroke", "tool": "lasso"]),
        (.firstExport(style: .inPlace), ["milestone": "firstExport", "style": "inPlace"]),
    ]) @available(iOS 18.0, macOS 15.0, *)
    func milestoneIsLogged(milestone: ActivationMilestone, info: [String: String]) {
        let logger = registeredLogger()

        ActivationRecorder().record(milestone)

        #expect(logger.loggedEvents.map(\.name) == ["Activation.milestoneReached"])
        #expect(logger.loggedEvents.map(\.info) == [info])
    }

    @Test @available(iOS 18.0, macOS 15.0, *)
    func milestoneIsLoggedOnlyOnce() {
        let logger = registeredLogger()

        // separate recorders share only what's been saved, as they would across launches
        ActivationRecorder().record(.firstStroke(tool: "magic"))
        ActivationRecorder().record(.firstStroke(tool: "manual"))

        #expect(logger.loggedEvents.map(\.info) == [["milestone": "firstStroke", "tool": "magic"]])
    }

    @Test @available(iOS 18.0, macOS 15.0, *)
    func milestonesAreIndependent() {
        let logger = registeredLogger()

        ActivationRecorder().record(.firstEditorOpen(reason: .library))
        ActivationRecorder().record(.firstStroke(tool: "magic"))
        ActivationRecorder().record(.firstExport(style: .copy))

        #expect(logger.loggedEvents.map { $0.info["milestone"] } == ["firstEditorOpen", "firstStroke", "firstExport"])
    }

    @Test @available(iOS 18.0, macOS 15.0, *)
    func everyPresentationIsLoggedButOnlyFirstReachesMilestone() {
        let logger = registeredLogger()

        EditorPresentationRecorder().recordPresentation(for: .library)
        EditorPresentationRecorder().recordPresentation(for: .fileURL)

        #expect(logger.loggedEvents.map(\.name) == [
            "PhotoEditingNavigationController.isPresented",
            "Activation.milestoneReached",
            "PhotoEditingNavigationController.isPresented",
        ])
        #expect(logger.loggedEvents.map { $0.info["reason"] } == ["library", "library", "fileURL"])
    }

    // MARK: Helpers

    @available(iOS 18.0, macOS 15.0, *)
    private func registeredLogger() -> SpyLogger {
        let logger = SpyLogger()
        Container.shared.logger.register { logger }
        return logger
    }
}
