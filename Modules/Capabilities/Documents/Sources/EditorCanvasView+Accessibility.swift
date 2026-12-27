//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

#if os(macOS)
import EditingEngine
import Observations

extension EditorCanvasView {
    /// Does what pressing a word in VoiceOver should do.
    func activate(_ word: WordObservation, _ activation: AccessibleWord.Activation) {
        switch activation {
        case .redact:
            // joining siblings can change the shape of a slanted word, which then isn't recognized as redacted
            redact([word], joinSiblings: false)
        case .unredact:
            unredact(word)
        }
    }
}
#endif
