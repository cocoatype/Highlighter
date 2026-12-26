//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics

import FactoryKit

public extension Container {
    /// The scale to render brush images at when the caller doesn't give one: the main screen's scale.
    var brushScale: Factory<CGFloat> {
        Factory(self) { BrushMask.defaultScale }
    }
}
