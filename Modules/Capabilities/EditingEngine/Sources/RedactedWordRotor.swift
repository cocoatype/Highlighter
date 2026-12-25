//  Created by Geoff Pado on 12/21/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Redactions

/// Finds redacted words for an accessibility rotor that moves between them.
public enum RedactedWordRotor {
    public static var name: String { Strings.RedactedWordRotor.name }

    public enum Direction: Equatable, Sendable {
        case previous
        case next
    }

    /// The index of the closest redacted word before or after another word, or `nil` if there isn't one. The search
    /// doesn't wrap around.
    ///
    /// - Parameter index: The index of the word to start from, which is never returned.
    /// - Parameter words: The words in the image, in reading order.
    public static func indexOfRedactedWord(
        _ direction: Direction,
        from index: Int,
        in words: [AccessibleWord],
        redactions: [Redaction]
    ) -> Int? {
        switch direction {
        case .previous:
            words[..<index].lastIndex { $0.isRedacted(in: redactions) }
        case .next:
            words[(index + 1)...].firstIndex { $0.isRedacted(in: redactions) }
        }
    }
}
