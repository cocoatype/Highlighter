//  Created by Geoff Pado on 5/29/20.
//  Copyright © 2020 Cocoatype, LLC. All rights reserved.

import Foundation

#if canImport(UIKit)
import UIKit
#endif

import DesignSystem
import Geometry
import Observations

extension Redaction {
    public init(_ wordObservations: [WordObservation], rgb: RGB) {
        let parts = wordObservations.reduce(into: [UUID: [WordObservation]]()) { result, wordObservation in
            let textObservationUUID = wordObservation.textObservationUUID
            var siblingObservations = result[textObservationUUID] ?? []
            siblingObservations.append(wordObservation)
            result[textObservationUUID] = siblingObservations
        }.values.map { siblingObservations in
            MinimumAreaShapeFinder.minimumAreaShape(for: siblingObservations.map(\.bounds))
        }.map(RedactionPart.shape)

        self.init(rgb: rgb, parts: parts)
    }

    #if canImport(UIKit)
    public init(_ wordObservations: [WordObservation], color: UIColor) {
        self.init(wordObservations, rgb: RGB(color: color))
    }
    #endif
}
