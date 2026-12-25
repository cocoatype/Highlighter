//  Created by Geoff Pado on 7/1/22.
//  Copyright © 2022 Cocoatype, LLC. All rights reserved.

import UIKit

import EditingEngine

class RedactedWordObservationRotor: UIAccessibilityCustomRotor {
    init(accessibilityElements: [WordObservationAccessibilityElement]?) {
        super.init(name: RedactedWordRotor.name) { predicate in
            guard let accessibilityElements = accessibilityElements,
                  let currentElement = predicate.currentItem.targetElement as? WordObservationAccessibilityElement,
                  let currentIndex = accessibilityElements.firstIndex(of: currentElement),
                  let direction = RedactedWordRotor.Direction(predicate.searchDirection),
                  let foundIndex = RedactedWordRotor.indexOfRedactedWord(
                      direction,
                      from: currentIndex,
                      in: accessibilityElements.map(\.word),
                      redactions: currentElement.redactions
                  )
            else { return nil }

            return UIAccessibilityCustomRotorItemResult(targetElement: accessibilityElements[foundIndex], targetRange: nil)
        }
    }
}

private extension RedactedWordRotor.Direction {
    init?(_ direction: UIAccessibilityCustomRotor.Direction) {
        switch direction {
        case .previous: self = .previous
        case .next: self = .next
        @unknown default: return nil
        }
    }
}
