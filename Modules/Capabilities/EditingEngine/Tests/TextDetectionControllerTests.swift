//  Created by Geoff Pado on 11/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics
import Foundation
import Testing

import FactoryKit
import FactoryTesting

import DefaultsDoubles
import Detections
import EditingEngineDoubles
import Geometry
import LoggingDoubles
import Observations

@testable import EditingEngine
@testable import Logging

extension AutoRedactionTests {
    @MainActor @Suite(.container)
    struct TextDetectionControllerTests {
        init() {
            Container.shared.defaults.register { @MainActor in
                StubDefaultsProvider(autoRedactions: ["secret": true])
            }
        }

        @Test func autoRedactsOnceRedactableObservationsAreUpdated() async throws {
            Container.shared.textDetector.register { StubTextDetector(recognizedStrings: ["secret", "public"]) }
            let secret = observation(for: "secret")
            let canvas = SpyEditingCanvas(redactableCharacterObservations: [secret, observation(for: "public")])

            await controller(for: canvas).detectTextAndAutoRedact(in: try blankImage())

            #expect(canvas.textObservations?.count == 0)
            #expect(canvas.recognizedTextObservations?.map(\.string) == ["secret", "public"])
            #expect(canvas.calls == [
                .redactableCharacterObservationsUpdated,
                .redact([secret], joinSiblings: false),
            ])
        }

        @Test func doesNotAutoRedactUnlistedText() async throws {
            Container.shared.textDetector.register { StubTextDetector(recognizedStrings: ["public"]) }
            let canvas = SpyEditingCanvas(redactableCharacterObservations: [observation(for: "public")])

            await controller(for: canvas).detectTextAndAutoRedact(in: try blankImage())

            #expect(canvas.calls == [.redactableCharacterObservationsUpdated])
        }

        @Test func canceledDetectionDoesNotChangeCanvas() async throws {
            Container.shared.textDetector.register { StubTextDetector(recognizedStrings: ["secret"]) }
            let canvas = SpyEditingCanvas(redactableCharacterObservations: [observation(for: "secret")])
            let controller = controller(for: canvas)
            let image = try blankImage()

            // the task can't start until this test suspends, so it's always canceled first
            let task = Task { await controller.detectTextAndAutoRedact(in: image) }
            task.cancel()
            await task.value

            #expect(canvas.textObservations == nil)
            #expect(canvas.recognizedTextObservations == nil)
            #expect(canvas.calls.isEmpty)
        }

        // MARK: Errors

        @Test @available(iOS 18.0, macOS 15.0, *)
        func failedRecognitionLogsErrorWithoutAutoRedacting() async throws {
            let logger = SpyLogger()
            Container.shared.logger.register { logger }
            Container.shared.textDetector.register { StubTextDetector(recognitionError: TextDetectorError.resultsMissing) }
            let canvas = SpyEditingCanvas(redactableCharacterObservations: [observation(for: "secret")])

            await controller(for: canvas).detectTextAndAutoRedact(in: try blankImage())

            #expect(canvas.textObservations?.count == 0)
            #expect(canvas.recognizedTextObservations == nil)
            #expect(canvas.calls.isEmpty)
            try expectSingleLoggedError(in: logger)
        }

        @Test @available(iOS 18.0, macOS 15.0, *)
        func failedDetectionLogsErrorAndStillAutoRedacts() async throws {
            let logger = SpyLogger()
            Container.shared.logger.register { logger }
            Container.shared.textDetector.register {
                StubTextDetector(recognizedStrings: ["secret"], detectionError: TextDetectorError.resultsMissing)
            }
            let secret = observation(for: "secret")
            let canvas = SpyEditingCanvas(redactableCharacterObservations: [secret])

            await controller(for: canvas).detectTextAndAutoRedact(in: try blankImage())

            #expect(canvas.textObservations == nil)
            #expect(canvas.calls.last == .redact([secret], joinSiblings: false))
            try expectSingleLoggedError(in: logger)
        }

        // MARK: Helpers

        private func controller(for canvas: SpyEditingCanvas) -> TextDetectionController {
            TextDetectionController(canvas: canvas, autoRedactor: AutoRedactor(canvas: canvas))
        }

        @available(iOS 18.0, macOS 15.0, *)
        private func expectSingleLoggedError(in logger: SpyLogger) throws {
            #expect(logger.loggedEvents.count == 1)
            let event = try #require(logger.loggedEvents.first)
            #expect(event.info["TelemetryDeck.Error.id"] == "TextDetectorError.resultsMissing")
            #expect(event.info["Highlighter.Error.module"] == "Editing")
            #expect(event.info["Highlighter.Error.type"] == "PhotoEditingViewController")
        }

        private func observation(for word: String) -> CharacterObservation {
            CharacterObservation(
                bounds: Shape(bottomLeft: .zero, bottomRight: .zero, topLeft: .zero, topRight: .zero),
                textObservationUUID: UUID(),
                associatedString: word,
                range: word.startIndex..<word.endIndex
            )
        }

        private func blankImage() throws -> DetectableImage {
            let context = try #require(CGContext(
                data: nil,
                width: 1,
                height: 1,
                bitsPerComponent: 8,
                bytesPerRow: 0,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ))
            return try DetectableImage(cgImage: #require(context.makeImage()))
        }
    }
}
