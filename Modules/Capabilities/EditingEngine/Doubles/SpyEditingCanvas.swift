//  Created by Geoff Pado on 12/21/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import EditingEngine
import Observations

@MainActor
public final class SpyEditingCanvas: EditingCanvas {
    public init(
        redactableCharacterObservations: [CharacterObservation] = [],
        recognizedTextObservations: [RecognizedTextObservation]? = nil
    ) {
        self.redactableCharacterObservations = redactableCharacterObservations
        self.recognizedTextObservations = recognizedTextObservations
    }

    public let redactableCharacterObservations: [CharacterObservation]
    public let recognizedTextObservations: [RecognizedTextObservation]?

    public private(set) var calls = [Call]()

    public func redact(_ observations: [any TextObservation], joinSiblings: Bool) {
        calls.append(.redact(observations.compactMap { $0 as? CharacterObservation }, joinSiblings: joinSiblings))
    }

    public func unredact(_ observation: any TextObservation) {
        guard let observation = observation as? CharacterObservation else { return }
        calls.append(.unredact(observation))
    }

    public enum Call: Equatable {
        case redact([CharacterObservation], joinSiblings: Bool)
        case unredact(CharacterObservation)
    }
}
