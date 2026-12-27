//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import Observations
import Redactions

extension EditorCanvasView {
    func redact(_ observations: [any TextObservation], joinSiblings: Bool) {
        if joinSiblings, let wordObservations = observations as? [WordObservation] {
            redactionList.add(Redaction(wordObservations, rgb: color))
        } else {
            redactionList.add(observations.map { Redaction($0, rgb: color) })
        }
    }

    func unredact(_ observation: any TextObservation) {
        redactionList.removeRedactions { Redaction(observation, rgb: $0.rgb) == $0 }
    }
}
#endif
