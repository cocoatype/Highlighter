//  Created by Geoff Pado on 12/20/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Observations

/// Keeps the list of character observations that can be redacted up to date as text is detected and recognized.
///
/// Each update replaces the one before it: a calculation that's still running is canceled, and its result is ignored.
@MainActor
public final class RedactableObservationUpdater {
    /// The result of the latest finished calculation.
    public private(set) var redactableCharacterObservations = [CharacterObservation]()

    public init() {}

    /// Starts calculating new redactable observations, canceling any calculation in progress.
    public func update(
        detectedCharacterObservations: [CharacterObservation],
        recognizedCharacterObservations: [CharacterObservation]
    ) {
        calculationTask?.cancel()
        calculationTask = Task { [weak self] in
            let calculator = ObservationCalculator(
                detectedCharacterObservations: detectedCharacterObservations,
                recognizedCharacterObservations: recognizedCharacterObservations
            )
            let calculatedObservations = await calculator.calculatedObservations

            guard Task.isCancelled == false else { return }
            self?.redactableCharacterObservations = calculatedObservations
        }
    }

    /// Waits until `redactableCharacterObservations` reflects the latest update.
    public func waitForUpdates() async {
        // a newer calculation may replace the one being awaited, so keep
        // waiting until the latest one has finished
        while let task = calculationTask {
            await task.value
            guard task != calculationTask else { return }
        }
    }

    private var calculationTask: Task<Void, Never>?
}
