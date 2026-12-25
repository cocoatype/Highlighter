//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics

/// The scales that zooming in and out steps through. At a scale of 1, each of the image's pixels is one point wide.
public enum ZoomStops {
    public static let all: [CGFloat] = [
        0.05, 0.1, 0.15, 0.2, 0.3, 0.4, 0.5, 0.75, 1.0, 1.5,
        2.0, 3.0, 4.0, 5.0, 6.0, 7.0, 8.0, 9.0, 10.0, 11.0,
        12.0, 13.0, 14.0, 15.0, 16.0, 17.0, 18.0, 19.0, 20.0, 21.0,
        22.0, 23.0, 24.0, 25.0, 26.0, 27.0, 28.0, 29.0, 30.0,
    ]

    /// The next stop after a scale, or `nil` if it's at or past the last one.
    public static func stop(above scale: CGFloat) -> CGFloat? {
        all.first { $0 > scale }
    }

    /// The last stop before a scale, or `nil` if it's at or before the first one.
    public static func stop(below scale: CGFloat) -> CGFloat? {
        all.last { $0 < scale }
    }
}
