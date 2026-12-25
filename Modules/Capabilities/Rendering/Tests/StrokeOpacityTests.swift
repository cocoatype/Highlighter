//  Created by Geoff Pado on 12/25/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import CoreGraphics
import Testing

import FactoryKit
import FactoryTesting

import Brushes

@testable import Rendering

@Suite(.container)
struct StrokeOpacityTests {
    private static let scales: [CGFloat] = [1, 2, 3]
    private static let lineWidths: [CGFloat] = [1, 3, 6.7, 10, 20, 80]

    @Test(arguments: scales, TestStroke.allCases)
    func strokeHidesWhatIsUnderneath(scale: CGFloat, stroke: TestStroke) throws {
        Container.shared.brushScale.register { scale }

        for lineWidth in Self.lineWidths {
            let render = try StrokeRender(stroke: stroke, lineWidth: lineWidth, scale: scale)
            #expect(try render.differenceInsideEdges() == 0, "line width \(lineWidth)")
        }
    }

    @Test(arguments: scales, TestStroke.allCases)
    func strokeStaysWithinStamps(scale: CGFloat, stroke: TestStroke) throws {
        Container.shared.brushScale.register { scale }

        for lineWidth in Self.lineWidths {
            let render = try StrokeRender(stroke: stroke, lineWidth: lineWidth, scale: scale)
            #expect(try render.pixelsOutsideStamps() == 0, "line width \(lineWidth)")
        }
    }

    /// Only the ends and the edges of a stroke are allowed to look different, and only a little.
    @Test(arguments: [2, 3] as [CGFloat], [TestStroke.horizontal, .vertical, .angled, .curved, .corner])
    func strokeLooksLikeStamps(scale: CGFloat, stroke: TestStroke) throws {
        Container.shared.brushScale.register { scale }

        for lineWidth in [20, 40, 80] as [CGFloat] {
            let render = try StrokeRender(stroke: stroke, lineWidth: lineWidth, scale: scale)
            let change = try render.averageChangeFromStamps()
            #expect(change < 10, "line width \(lineWidth)")
        }
    }
}
