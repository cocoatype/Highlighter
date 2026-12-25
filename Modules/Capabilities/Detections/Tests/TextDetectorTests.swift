//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics
import Testing

import FactoryKit
import FactoryTesting

import Logging
import LoggingDoubles

@testable import Detections

@Suite(.container)
struct TextDetectorTests {
    init() {
        Container.shared.logger.register { StubLogger() }
    }

    @available(iOS 16.0, *)
    @Test(.timeLimit(.minutes(1)))
    func recognizeTextThrowsWhenRecognitionFails() async throws {
        let image = try Self.makeUnrecognizableImage()

        let error = try await Self.error { _ = try await TextDetector().recognizeText(in: image) }
        #expect(error as? TextDetectorError == .resultsMissing)
    }

    @available(iOS 16.0, *)
    @Test(.timeLimit(.minutes(1)))
    func recognizeWordsThrowsWhenRecognitionFails() async throws {
        let image = try Self.makeUnrecognizableImage()

        let error = try await Self.error { _ = try await TextDetector().recognizeWords(in: image) }
        #expect(error as? TextDetectorError == .resultsMissing)
    }

    /// The error thrown by `operation`, or `nil` if it succeeded.
    ///
    /// The result arrives through a stream because waiting on a stream ends when the test's time limit cancels it. If
    /// `operation` never finishes, the test fails instead of hanging the whole test run.
    private static func error(from operation: @escaping @Sendable () async throws -> Void) async throws -> (any Error)? {
        let (stream, continuation) = AsyncStream.makeStream(of: (any Error)?.self)
        let task = Task {
            do {
                try await operation()
                continuation.yield(nil)
            } catch {
                continuation.yield(error)
            }
            continuation.finish()
        }
        defer { task.cancel() }

        var results = stream.makeAsyncIterator()
        return try #require(await results.next(), "operation never finished")
    }

    /// An image that's too small for Vision, which only accepts images more than 2 pixels on each side.
    private static func makeUnrecognizableImage() throws -> DetectableImage {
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
