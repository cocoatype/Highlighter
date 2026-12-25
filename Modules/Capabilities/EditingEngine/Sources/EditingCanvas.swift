//  Created by Geoff Pado on 12/21/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Observations

/// The place where an image is edited. It holds the text found in the image, and applies redactions to that text.
@MainActor
public protocol EditingCanvas: AnyObject {
    /// The character observations that can be redacted.
    var redactableCharacterObservations: [CharacterObservation] { get }

    /// The detected areas of text, or `nil` if text hasn't been detected yet.
    var textObservations: [TextRectangleObservation]? { get set }

    /// The recognized lines of text, in reading order, or `nil` if text hasn't been recognized yet.
    var recognizedTextObservations: [RecognizedTextObservation]? { get set }

    /// Waits until `redactableCharacterObservations` reflects the current text and recognized text observations.
    func redactableCharacterObservationsUpdated() async

    /// Redacts the observations, optionally as one redaction for each line of text rather than for each observation.
    func redact(_ observations: [any TextObservation], joinSiblings: Bool)

    /// Removes any redactions that cover exactly this observation.
    func unredact(_ observation: any TextObservation)
}
