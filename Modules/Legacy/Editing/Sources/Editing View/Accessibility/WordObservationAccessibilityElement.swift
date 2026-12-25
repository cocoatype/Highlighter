//  Created by Geoff Pado on 8/4/19.
//  Copyright © 2019 Cocoatype, LLC. All rights reserved.

#if canImport(UIKit)
import UIKit

import EditingEngine
import Observations
import Redactions

class WordObservationAccessibilityElement: UIAccessibilityElement {
    init(_ wordObservation: WordObservation, in workspaceView: PhotoEditingWorkspaceView, onActivate: @escaping (WordObservation, AccessibleWord.Activation) -> Bool) {
        self.word = AccessibleWord(wordObservation)
        self.onActivate = onActivate
        super.init(accessibilityContainer: workspaceView)

        accessibilityLabel = word.label
        accessibilityFrameInContainerSpace = wordObservation.bounds.boundingBox
        accessibilityTraits = .button
        accessibilityValue = word.value(in: redactions)
    }

    private let onActivate: (WordObservation, AccessibleWord.Activation) -> Bool
    override func accessibilityActivate() -> Bool {
        return onActivate(word.observation, word.activation(in: redactions))
    }

    let word: AccessibleWord
    private var workspaceView: PhotoEditingWorkspaceView? { return accessibilityContainer as? PhotoEditingWorkspaceView }

    /// The redactions in the workspace that this element belongs to.
    var redactions: [Redaction] { workspaceView?.redactions ?? [] }

    static func == (lhs: WordObservationAccessibilityElement, rhs: WordObservationAccessibilityElement) -> Bool {
        lhs.word.observation.textObservationUUID == rhs.word.observation.textObservationUUID
    }
}
#endif
