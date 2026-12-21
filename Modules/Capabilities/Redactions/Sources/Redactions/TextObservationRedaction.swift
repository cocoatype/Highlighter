//  Created by Geoff Pado on 7/29/19.
//  Copyright © 2019 Cocoatype, LLC. All rights reserved.

#if canImport(UIKit)
import UIKit
#endif

import DesignSystem
import Observations

extension Redaction {
    public init<ObservationType: TextObservation>(_ textObservation: ObservationType, rgb: RGB) {
        let shape = textObservation.bounds
        self.init(rgb: rgb, parts: [.shape(shape)])
    }

    #if canImport(UIKit)
    public init<ObservationType: TextObservation>(_ textObservation: ObservationType, color: UIColor) {
        self.init(textObservation, rgb: RGB(color: color))
    }
    #endif
}
