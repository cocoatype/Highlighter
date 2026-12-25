//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Foundation

import FactoryKit

extension Container {
    /// How long to wait before requesting a review, so the request doesn't appear while a share sheet is being dismissed.
    var ratingRequestDelay: Factory<TimeInterval> {
        Factory(self) { 2 }
    }
}
