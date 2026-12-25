//  Created by Geoff Pado on 12/21/26.
//  Copyright © 2026 Cocoatype, LLC. All rights reserved.

import Testing

import Tools

@testable import EditingEngine

struct ToolLineStyleTests {
    @Test(arguments: [HighlighterTool.magic, .manual, .eraser])
    func brushToolsHaveSolidStandardLines(tool: HighlighterTool) {
        let style = ToolLineStyle(tool: tool, zoomScale: 1)

        #expect(style.lineWidth == 10)
        #expect(style.dashPattern == nil)
    }

    @Test func lassoHasThinDashedLine() {
        let style = ToolLineStyle(tool: .lasso, zoomScale: 1)

        #expect(style.lineWidth == 3)
        #expect(style.dashPattern == [5, 8])
    }

    @Test(arguments: [(0.5, 20.0), (2, 5)])
    func standardLineScalesInverselyWithZoom(zoomScale: Double, lineWidth: Double) {
        #expect(ToolLineStyle(tool: .magic, zoomScale: zoomScale).lineWidth == lineWidth)
    }

    @Test func lassoLineScalesInverselyWithZoom() {
        let style = ToolLineStyle(tool: .lasso, zoomScale: 2)

        #expect(style.lineWidth == 1.5)
        #expect(style.dashPattern == [2.5, 4])
    }
}
