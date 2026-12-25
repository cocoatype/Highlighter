//  Created by Geoff Pado on 12/21/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import DesignSystem
import Observations
import Redactions

/// How a word in an image is described to assistive technologies, and what happens when it's activated.
///
/// Whether the word is redacted is worked out from the redactions that are passed in, so it's never out of date.
public struct AccessibleWord {
    public let observation: WordObservation

    public init(_ observation: WordObservation) {
        self.observation = observation
    }

    public var label: String { observation.string }

    /// The localized accessibility value, or `nil` if the word isn't redacted.
    public func value(in redactions: [Redaction]) -> String? {
        isRedacted(in: redactions) ? Strings.AccessibleWord.redactedValue : nil
    }

    /// Whether there's a redaction, of any color, that covers exactly this word.
    public func isRedacted(in redactions: [Redaction]) -> Bool {
        redactions.contains { existingRedaction in
            Redaction(observation, rgb: existingRedaction.rgb) == existingRedaction
        }
    }

    /// What activating the word should do. Activating a word toggles whether it's redacted.
    public func activation(in redactions: [Redaction]) -> Activation {
        isRedacted(in: redactions) ? .unredact : .redact
    }

    public enum Activation: Equatable, Sendable {
        case redact
        case unredact
    }
}
