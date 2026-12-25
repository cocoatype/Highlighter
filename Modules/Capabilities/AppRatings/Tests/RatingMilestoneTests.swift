//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Testing

@testable import AppRatings

struct RatingMilestoneTests {
    @Test(arguments: [
        (0, Int?.none),
        (2, nil),
        (3, 3),
        (11, 3),
        (12, 12),
        (29, 12),
        (30, 30),
        (59, 30),
        (60, 60),
        (100, 90),
    ])
    func latest(numberOfSaves: Int, milestone: Int?) {
        #expect(RatingMilestone.latest(forNumberOfSaves: numberOfSaves) == milestone)
    }
}
