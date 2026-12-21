//  Created by Geoff Pado on 5/15/19.
//  Copyright © 2019 Cocoatype, LLC. All rights reserved.

import Foundation

#if canImport(UIKit)
import UIKit
#endif

import DesignSystem
import Geometry
import Observations

extension Redaction {
    public init?(_ characterObservations: [CharacterObservation], rgb: RGB) {
        guard characterObservations.count > 0 else { return nil }

        let parts = characterObservations.reduce(into: [UUID: [CharacterObservation]]()) { result, characterObservation in
            let textObservationUUID = characterObservation.textObservationUUID
            var siblingObservations = result[textObservationUUID] ?? []
            siblingObservations.append(characterObservation)
            result[textObservationUUID] = siblingObservations
        }.values.map { siblingObservations in
            MinimumAreaShapeFinder.minimumAreaShape(for: siblingObservations.map(\.bounds))
        }.map(RedactionPart.shape)

        self.init(rgb: rgb, parts: parts)
    }

    #if canImport(UIKit)
    public init?(_ characterObservations: [CharacterObservation], color: UIColor) {
        self.init(characterObservations, rgb: RGB(color: color))
    }
    #endif
}
