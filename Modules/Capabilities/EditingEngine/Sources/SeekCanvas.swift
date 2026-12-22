//  Created by Geoff Pado on 12/21/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Observations

/// The place where the results of a search are previewed and redacted.
@MainActor
public protocol SeekCanvas: AnyObject {
    /// The character observations that can be searched.
    var redactableCharacterObservations: [CharacterObservation] { get }

    /// The search results being previewed. The preview is hidden when this is empty.
    var seekPreviewObservations: [CharacterObservation] { get set }

    /// Redacts the observations, optionally as one redaction for each line of text rather than for each observation.
    func redact(_ observations: [any TextObservation], joinSiblings: Bool)
}
