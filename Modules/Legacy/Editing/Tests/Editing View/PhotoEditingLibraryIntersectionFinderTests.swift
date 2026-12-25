//  Created by Geoff Pado on 12/24/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics
import Testing

@testable import Editing

struct PhotoEditingLibraryIntersectionFinderTests {
    private let finder = PhotoEditingLibraryIntersectionFinder()
    private let square = CGPath(rect: CGRect(x: 0, y: 0, width: 20, height: 20), transform: nil)

    @Test func crossingPathsIntersect() {
        let crossing = CGPath(rect: CGRect(x: 5, y: -10, width: 5, height: 40), transform: nil)
        #expect(finder.intersectionExists(between: square, and: crossing))
    }

    @Test func separatePathsDoNotIntersect() {
        let separate = CGPath(rect: CGRect(x: 50, y: 50, width: 5, height: 5), transform: nil)
        #expect(finder.intersectionExists(between: square, and: separate) == false)
    }
}
