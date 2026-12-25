//  Created by Geoff Pado on 12/21/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import EditingEngine
import Observations

@MainActor
public final class SpySeekCanvas: SeekCanvas {
    public init(redactableCharacterObservations: [CharacterObservation] = []) {
        self.redactableCharacterObservations = redactableCharacterObservations
    }

    public let redactableCharacterObservations: [CharacterObservation]
    public var seekPreviewObservations = [CharacterObservation]()

    public private(set) var redactCalls = [RedactCall]()

    public func redact(_ observations: [any TextObservation], joinSiblings: Bool) {
        redactCalls.append(RedactCall(
            observations: observations.compactMap { $0 as? CharacterObservation },
            joinSiblings: joinSiblings
        ))
    }

    public struct RedactCall: Equatable {
        public let observations: [CharacterObservation]
        public let joinSiblings: Bool

        public init(observations: [CharacterObservation], joinSiblings: Bool) {
            self.observations = observations
            self.joinSiblings = joinSiblings
        }
    }
}
