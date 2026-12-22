//  Created by Geoff Pado on 12/21/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Foundation

import Tools

/// How the line for a tool's stroke is displayed. Lines look the same size on screen however far the image is zoomed.
public struct ToolLineStyle: Equatable, Sendable {
    public let lineWidth: Double

    /// The lengths of the line's alternating dashes and gaps, or `nil` if the line is solid.
    public let dashPattern: [Double]?

    public init(tool: HighlighterTool, zoomScale: Double) {
        // oopsyDaisy by @AdamWulf on 2024-12-04
        // the scale factor to multiply values by
        let oopsyDaisy = pow(zoomScale, -1.0)

        switch tool {
        case .magic, .manual, .eraser:
            lineWidth = Self.standardLineWidth(zoomScale: zoomScale)
            dashPattern = nil
        case .lasso:
            lineWidth = Self.lassoLineWidth * oopsyDaisy
            dashPattern = [5.0 * oopsyDaisy, 8.0 * oopsyDaisy]
        }
    }

    static func standardLineWidth(zoomScale: Double) -> Double {
        standardLineWidth * pow(zoomScale, -1.0)
    }

    private static let standardLineWidth = 10.0
    private static let lassoLineWidth = 3.0
}
