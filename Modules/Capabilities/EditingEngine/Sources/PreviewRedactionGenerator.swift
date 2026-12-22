//  Created by Geoff Pado on 12/20/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import DesignSystem
import Observations
import Redactions

/// Makes the redactions that preview which text can be redacted, before anything is redacted.
public struct PreviewRedactionGenerator: Sendable {
    private let rgb: RGB

    public init(rgb: RGB) {
        self.rgb = rgb
    }

    /// Redactions covering all of the text in an image, with one redaction for each text observation.
    public func fullTextRedactions(
        detectedCharacterObservations: [CharacterObservation],
        recognizedCharacterObservations: [CharacterObservation]
    ) async -> [Redaction] {
        let calculator = ObservationCalculator(
            detectedCharacterObservations: detectedCharacterObservations,
            recognizedCharacterObservations: recognizedCharacterObservations
        )

        return await calculator.calculatedObservationsByUUID.values.compactMap { observations in
            Redaction(observations, rgb: rgb)
        }
    }

    /// Redactions covering the results of a search, with one redaction for each character observation.
    public func seekRedactions(for characterObservations: [CharacterObservation]) -> [Redaction] {
        characterObservations.compactMap { Redaction([$0], rgb: rgb) }
    }
}
