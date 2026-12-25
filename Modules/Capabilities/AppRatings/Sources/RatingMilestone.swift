//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

/// The numbers of saves at which it's worth asking for a review.
enum RatingMilestone {
    private static let initialMilestones = [3, 12]
    private static let repeatingInterval = 30

    /// The most recent milestone reached by a number of saves, or `nil` before the first one.
    static func latest(forNumberOfSaves numberOfSaves: Int) -> Int? {
        if numberOfSaves >= repeatingInterval {
            numberOfSaves - numberOfSaves % repeatingInterval
        } else {
            initialMilestones.last { $0 <= numberOfSaves }
        }
    }
}
