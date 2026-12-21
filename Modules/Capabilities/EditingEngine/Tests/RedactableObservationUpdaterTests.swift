//  Created by Geoff Pado on 12/20/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics
import Foundation
import Testing

import FactoryKit
import FactoryTesting

import Geometry
import Observations

@testable import EditingEngine

@MainActor @Suite(.container)
struct RedactableObservationUpdaterTests {
    @Test func startsEmpty() async {
        let updater = RedactableObservationUpdater()

        await updater.waitForUpdates()

        #expect(updater.redactableCharacterObservations.isEmpty)
    }

    @Test func calculatesFromDetectedAndRecognizedObservations() async {
        let updater = RedactableObservationUpdater()
        let detected = observation(x: 0)
        let recognized = observation(x: 50)

        updater.update(detectedCharacterObservations: [detected], recognizedCharacterObservations: [recognized])
        await updater.waitForUpdates()

        #expect(Set(updater.redactableCharacterObservations) == [detected, recognized])
    }

    @Test func keepsPreviousObservationsUntilCalculationFinishes() async {
        let updater = RedactableObservationUpdater()
        let first = observation(x: 0)
        let second = observation(x: 50)
        updater.update(detectedCharacterObservations: [], recognizedCharacterObservations: [first])
        await updater.waitForUpdates()

        updater.update(detectedCharacterObservations: [], recognizedCharacterObservations: [second])
        #expect(updater.redactableCharacterObservations == [first])

        await updater.waitForUpdates()
        #expect(updater.redactableCharacterObservations == [second])
    }

    @Test func ignoresSupersededCalculationThatFinishesLast() async {
        // comparing an observation at the blocked position waits until the finder is released, so the first
        // calculation can't finish until after the second one has
        let finder = BlockingIntersectionFinder(blockedX: 0)
        Container.shared.intersectionFinder.register { finder }
        let updater = RedactableObservationUpdater()
        let superseded = observation(x: 0)
        let latest = observation(x: 50)

        updater.update(detectedCharacterObservations: [superseded], recognizedCharacterObservations: [observation(x: 100)])
        await finder.waitUntilBlocked()

        let supersededWait = Task { await updater.waitForUpdates() }
        await Task.yield()

        updater.update(detectedCharacterObservations: [], recognizedCharacterObservations: [latest])
        await updater.waitForUpdates()
        #expect(updater.redactableCharacterObservations == [latest])

        finder.release()
        await supersededWait.value
        #expect(updater.redactableCharacterObservations == [latest])
    }

    // MARK: Helpers

    private func observation(x: Double) -> CharacterObservation {
        let bounds = Shape(
            bottomLeft: CGPoint(x: x, y: 10),
            bottomRight: CGPoint(x: x + 10, y: 10),
            topLeft: CGPoint(x: x, y: 0),
            topRight: CGPoint(x: x + 10, y: 0)
        )
        return CharacterObservation(bounds: bounds, textObservationUUID: UUID())
    }
}

/// Finds no intersections, but blocks while looking at a path that starts at `blockedX` until it's released.
private final class BlockingIntersectionFinder: IntersectionFinder {
    private let blockedX: Double
    private let releaseSemaphore = DispatchSemaphore(value: 0)
    private let blocked = AsyncStream<Void>.makeStream()

    init(blockedX: Double) {
        self.blockedX = blockedX
    }

    func waitUntilBlocked() async {
        for await _ in blocked.stream { return }
    }

    func release() {
        releaseSemaphore.signal()
    }

    func intersectionExists(between lhs: CGPath, and rhs: CGPath) -> Bool {
        if lhs.boundingBox.minX == blockedX {
            blocked.continuation.yield()
            releaseSemaphore.wait()
        }
        return false
    }
}
