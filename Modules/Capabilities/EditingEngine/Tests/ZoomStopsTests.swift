//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics
import Testing

@testable import EditingEngine

struct ZoomStopsTests {
    @Test(arguments: [(0.01, 0.05), (0.05, 0.1), (0.8, 1), (1, 1.5), (29.5, 30), (30, nil), (40, nil)] as [(CGFloat, CGFloat?)])
    func stopAbove(scale: CGFloat, expectedStop: CGFloat?) {
        #expect(ZoomStops.stop(above: scale) == expectedStop)
    }

    @Test(arguments: [(40, 30), (30, 29), (1.2, 1), (1, 0.75), (0.06, 0.05), (0.05, nil), (0.01, nil)] as [(CGFloat, CGFloat?)])
    func stopBelow(scale: CGFloat, expectedStop: CGFloat?) {
        #expect(ZoomStops.stop(below: scale) == expectedStop)
    }
}
