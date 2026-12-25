//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics

/// Finds whether two paths overlap at all, unlike `SystemIntersectionFinder`, which needs them to mostly overlap.
@available(iOS 16.0, macOS 13.0, *)
struct OverlapIntersectionFinder: IntersectionFinder {
    func intersectionExists(between lhs: CGPath, and rhs: CGPath) -> Bool {
        lhs.intersects(rhs)
    }
}
